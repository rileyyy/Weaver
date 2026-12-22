namespace Weaver.Domain;

/// <summary>The audit codes for one kind of lookup, which all share the same four admin operations.</summary>
public sealed record LookupAuditActions(string TargetType, string Created, string Updated, string Reordered, string Deleted)
{
    public static LookupAuditActions Status { get; } = new(
        AdminAuditTargetType.Status,
        AdminAuditAction.StatusCreated,
        AdminAuditAction.StatusUpdated,
        AdminAuditAction.StatusesReordered,
        AdminAuditAction.StatusDeleted);

    public static LookupAuditActions Type { get; } = new(
        AdminAuditTargetType.Type,
        AdminAuditAction.TypeCreated,
        AdminAuditAction.TypeUpdated,
        AdminAuditAction.TypesReordered,
        AdminAuditAction.TypeDeleted);

    public static LookupAuditActions Priority { get; } = new(
        AdminAuditTargetType.Priority,
        AdminAuditAction.PriorityCreated,
        AdminAuditAction.PriorityUpdated,
        AdminAuditAction.PrioritiesReordered,
        AdminAuditAction.PriorityDeleted);

    public static LookupAuditActions CustomField { get; } = new(
        AdminAuditTargetType.CustomField,
        AdminAuditAction.CustomFieldCreated,
        AdminAuditAction.CustomFieldUpdated,
        AdminAuditAction.CustomFieldsReordered,
        AdminAuditAction.CustomFieldDeleted);
}
