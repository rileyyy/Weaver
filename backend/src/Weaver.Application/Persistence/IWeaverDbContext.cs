using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using Microsoft.EntityFrameworkCore.Storage;
using Weaver.Domain;

namespace Weaver.Application.Persistence;

/// <summary>
/// What the application services need from the database: EF Core's own query and
/// change-tracking API, without the provider (Npgsql), the model configuration or the
/// migrations, which stay in Infrastructure. Deliberately not a generic repository: the
/// services compose EF queries directly.
/// </summary>
public interface IWeaverDbContext
{
    DbSet<Space> Spaces { get; }

    /// <summary>Append-only, like <see cref="WorkItemHistory"/>.</summary>
    DbSet<SpaceHistoryEntry> SpaceHistory { get; }

    DbSet<View> Views { get; }

    DbSet<DefaultView> DefaultViews { get; }

    DbSet<WorkItem> WorkItems { get; }

    DbSet<Status> Statuses { get; }

    DbSet<User> Users { get; }

    DbSet<RefreshToken> RefreshTokens { get; }

    DbSet<ApiKey> ApiKeys { get; }

    DbSet<WorkItemType> WorkItemTypes { get; }

    DbSet<CustomFieldDefinition> CustomFields { get; }

    DbSet<WorkItemPriority> WorkItemPriorities { get; }

    DbSet<Comment> Comments { get; }

    DbSet<CommentMention> CommentMentions { get; }

    DbSet<WorkItemLink> WorkItemLinks { get; }

    DbSet<WorkItemUrlLink> WorkItemUrlLinks { get; }

    DbSet<WorkItemAttachment> WorkItemAttachments { get; }

    DbSet<WorkItemRecurrence> WorkItemRecurrences { get; }

    DbSet<ServerSettings> ServerSettings { get; }

    /// <summary>Append-only: services add entries and never update or remove them.</summary>
    DbSet<WorkItemHistoryEntry> WorkItemHistory { get; }

    /// <summary>Append-only: services add entries through <c>AdminAuditRecorder</c> and never update or remove them.</summary>
    DbSet<AdminAuditEntry> AdminAuditLog { get; }

    /// <summary>Lets a long-running job discard a failed unit of work and carry on.</summary>
    ChangeTracker ChangeTracker { get; }

    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);

    /// <summary>For the few operations that need more than one SaveChanges to stay atomic.</summary>
    Task<IDbContextTransaction> BeginTransactionAsync(CancellationToken cancellationToken = default);
}
