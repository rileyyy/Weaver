using Microsoft.EntityFrameworkCore;
using Weaver.Application.Auth;
using Weaver.Application.Persistence;
using Weaver.Domain;
using Weaver.Domain.Exceptions;

namespace Weaver.Application.Services;

/// <summary>
/// The admin operations every lookup shares: listing, adding at the end, editing, reordering
/// and deleting with a replacement. Each works within a value's siblings, the other values of
/// its Space (see <see cref="SpaceLookupService{T}"/>). Subclasses say which table they use and
/// how work items are moved off a deleted value.
/// </summary>
public abstract class LookupService<T>(IWeaverDbContext db, IAdminAuthorizer admins, ICallerContext caller) : ILookupService<T> where T : LookupValue
{
    private readonly IAdminAuthorizer _admins = admins;
    private readonly AdminAuditRecorder _audit = new AdminAuditRecorder(db);

    protected IWeaverDbContext Db { get; } = db;

    /// <summary>Moving work items off a deleted value changes them, so each move is recorded.</summary>
    private protected WorkItemHistoryRecorder History { get; } = new WorkItemHistoryRecorder(db, caller);

    protected abstract DbSet<T> Values { get; }

    /// <summary>The kind's display name, for error messages ("Status", "Priority").</summary>
    protected abstract string Kind { get; }

    /// <summary>How many values must remain among siblings; deleting below it is refused.</summary>
    protected virtual int MinimumCount => 0;

    /// <summary>The values <paramref name="value"/> shares names, order and replacements with.</summary>
    protected abstract IQueryable<T> SiblingsOf(T value);

    /// <summary>The audit codes this kind's admin operations record under.</summary>
    protected abstract LookupAuditActions AuditActions { get; }

    /// <summary>
    /// The value as its audit entries describe it: a fresh object of plain values, so it can be
    /// taken before an edit and compared with one taken after.
    /// </summary>
    protected abstract object AuditStateOf(T value);

    /// <summary>What owns <paramref name="value"/> and its siblings, which a reorder is recorded against.</summary>
    private protected abstract Task<AdminAuditTarget> AuditScopeOfAsync(T value, CancellationToken ct);

    public async Task DeleteAsync(Guid actorUserId, Guid id, Guid? replacementId, CancellationToken ct = default)
    {
        var admin = await _admins.EnsureAdminAsync(actorUserId, ct);

        var value = await Values.FindAsync([id], ct)
            ?? throw new EntityNotFoundException(Kind, id);

        if (replacementId == id)
        {
            throw new DomainValidationException($"A {Kind.ToLowerInvariant()} can't be replaced by itself.");
        }

        var siblings = SiblingsOf(value);
        string? replacementName = null;
        if (replacementId is { } replacement)
        {
            replacementName = await siblings.Where(v => v.Id == replacement).Select(v => v.Name).FirstOrDefaultAsync(ct)
                ?? throw new EntityNotFoundException(Kind, replacement);
        }

        if (await siblings.CountAsync(ct) <= MinimumCount)
        {
            throw new LastLookupValueException(Kind);
        }

        await MoveWorkItemsAsync(value, replacementId, ct);
        Values.Remove(value);
        _audit.Record(
            admin,
            AuditActions.Deleted,
            AuditTarget(value),
            new { Value = AuditStateOf(value), ReplacementId = replacementId, ReplacementName = replacementName });
        await Db.SaveChangesAsync(ct);
    }

    protected static async Task<IReadOnlyList<T>> ListAsync(IQueryable<T> siblings, CancellationToken ct) =>
        await siblings.AsNoTracking().OrderBy(v => v.Order).ToListAsync(ct);

    protected async Task<IReadOnlyList<T>> ReorderWithinAsync(
        Guid actorUserId,
        IQueryable<T> siblings,
        IReadOnlyList<Guid> orderedIds,
        CancellationToken ct)
    {
        var admin = await _admins.EnsureAdminAsync(actorUserId, ct);

        var values = await siblings.ToDictionaryAsync(v => v.Id, ct);
        if (orderedIds.Count != values.Count || orderedIds.Distinct().Count() != values.Count
            || !orderedIds.All(values.ContainsKey))
        {
            throw new DomainValidationException($"The new order must list every {Kind.ToLowerInvariant()} exactly once.");
        }

        // Order has a unique index and Postgres checks it row by row, so writing the final
        // positions directly fails as soon as two values swap. Park every value on a negative
        // order first (never used otherwise), then write the real ones.
        var previousNames = values.Values.OrderBy(v => v.Order).Select(v => v.Name).ToList();
        var newNames = orderedIds.Select(id => values[id].Name).ToList();
        if (!previousNames.SequenceEqual(newNames))
        {
            var scope = await AuditScopeOfAsync(values[orderedIds[0]], ct);
            _audit.Record(admin, AuditActions.Reordered, scope, AdminAuditRecorder.Change(previousNames, newNames));
        }

        await using var transaction = await Db.BeginTransactionAsync(ct);
        for (var i = 0; i < orderedIds.Count; i++)
        {
            values[orderedIds[i]].MoveTo(-(i + 1));
        }
        await Db.SaveChangesAsync(ct);

        for (var i = 0; i < orderedIds.Count; i++)
        {
            values[orderedIds[i]].MoveTo(i);
        }
        await Db.SaveChangesAsync(ct);
        await transaction.CommitAsync(ct);

        return orderedIds.Select(id => values[id]).ToList();
    }

    /// <summary>Appends a new value after the current last of <paramref name="siblings"/>.</summary>
    protected async Task<T> AddWithinAsync(
        Guid actorUserId,
        IQueryable<T> siblings,
        Func<int, T> create,
        CancellationToken ct)
    {
        var admin = await _admins.EnsureAdminAsync(actorUserId, ct);

        var lastOrder = await siblings.MaxAsync(v => (int?)v.Order, ct);
        var value = create(lastOrder is null ? 0 : lastOrder.Value + 1);
        await EnsureNameFreeAsync(value, ct);

        Values.Add(value);
        _audit.Record(admin, AuditActions.Created, AuditTarget(value), AuditStateOf(value));
        await Db.SaveChangesAsync(ct);
        return value;
    }

    protected Task<T> EditAsync(Guid actorUserId, Guid id, Action<T> edit, CancellationToken ct) =>
        EditAsync(actorUserId, id, value =>
        {
            edit(value);
            return Task.CompletedTask;
        }, ct);

    /// <summary>For an edit that also has to change other rows, saved together with it.</summary>
    protected async Task<T> EditAsync(Guid actorUserId, Guid id, Func<T, Task> edit, CancellationToken ct)
    {
        var admin = await _admins.EnsureAdminAsync(actorUserId, ct);

        var value = await Values.FindAsync([id], ct)
            ?? throw new EntityNotFoundException(Kind, id);

        var before = AuditStateOf(value);
        await edit(value);
        await EnsureNameFreeAsync(value, ct);

        var after = AuditStateOf(value);
        if (HistoryJson.Serialize(before) != HistoryJson.Serialize(after))
        {
            _audit.Record(admin, AuditActions.Updated, AuditTarget(value), AdminAuditRecorder.Change(before, after));
        }

        await Db.SaveChangesAsync(ct);
        return value;
    }

    /// <summary>
    /// Moves every work item using <paramref name="deleted"/> onto the replacement, tracked so
    /// it is saved together with the delete.
    /// </summary>
    protected abstract Task MoveWorkItemsAsync(T deleted, Guid? replacementId, CancellationToken ct);

    private AdminAuditTarget AuditTarget(T value) => new(AuditActions.TargetType, value.Id, value.Name);

    /// <summary>Two sibling values with the same name would be indistinguishable in every picker.</summary>
    private async Task EnsureNameFreeAsync(T value, CancellationToken ct)
    {
        var name = value.Name.ToLower();
        if (await SiblingsOf(value).AnyAsync(v => v.Id != value.Id && v.Name.ToLower() == name, ct))
        {
            throw new LookupNameTakenException(Kind, value.Name);
        }
    }
}
