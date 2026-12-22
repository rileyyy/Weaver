using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Weaver.Domain;

namespace Weaver.Infrastructure.Configurations;

public class AdminAuditEntryConfiguration : IEntityTypeConfiguration<AdminAuditEntry>
{
    public void Configure(EntityTypeBuilder<AdminAuditEntry> builder)
    {
        builder.ToTable("AdminAuditLog");

        builder.Property(e => e.Id).UseIdentityAlwaysColumn();
        builder.Property(e => e.ActorUsername).IsRequired().HasMaxLength(User.MaxUsernameLength);
        builder.Property(e => e.Action).IsRequired().HasMaxLength(AdminAuditEntry.ActionMaxLength);
        builder.Property(e => e.TargetType).IsRequired().HasMaxLength(AdminAuditEntry.TargetTypeMaxLength);
        builder.Property(e => e.TargetName).HasMaxLength(AdminAuditEntry.TargetNameMaxLength);
        builder.Property(e => e.Details).HasColumnType("jsonb");

        // Deliberately no foreign keys, unlike work item history: the entry keeps the actor's and
        // target's names, so it reads the same after either is deleted, and an admin's own
        // audit trail mustn't stop their account from being deleted (ADR-0011).
        builder.HasIndex(e => new { e.ActorUserId, e.Id });
        builder.HasIndex(e => new { e.Action, e.Id });
    }
}
