namespace Weaver.Domain;

/// <summary>
/// The action codes an <see cref="AdminAuditEntry"/> can have: <c>target.verb</c>, stable
/// because they're stored and filtered on. Never rename one; add a new code instead.
/// </summary>
public static class AdminAuditAction
{
    public const string UserCreated = "user.created";
    public const string UserRenamed = "user.renamed";
    public const string UserPasswordReset = "user.passwordReset";
    public const string UserUnlocked = "user.unlocked";
    public const string UserAdminGranted = "user.adminGranted";
    public const string UserAdminRevoked = "user.adminRevoked";
    public const string UserDeactivated = "user.deactivated";
    public const string UserReactivated = "user.reactivated";
    public const string UserDeleted = "user.deleted";

    public const string AgentCreated = "agent.created";
    public const string AgentHandleChanged = "agent.handleChanged";
    public const string AgentDeactivated = "agent.deactivated";
    public const string AgentReactivated = "agent.reactivated";
    public const string AgentKeyIssued = "agent.keyIssued";
    public const string AgentKeyRevoked = "agent.keyRevoked";

    public const string SpaceCreated = "space.created";
    public const string SpaceRenamed = "space.renamed";
    public const string SpaceDoneHidingChanged = "space.doneHidingChanged";

    public const string StatusCreated = "status.created";
    public const string StatusUpdated = "status.updated";
    public const string StatusesReordered = "status.reordered";
    public const string StatusDeleted = "status.deleted";

    public const string TypeCreated = "type.created";
    public const string TypeUpdated = "type.updated";
    public const string TypesReordered = "type.reordered";
    public const string TypeDeleted = "type.deleted";

    public const string PriorityCreated = "priority.created";
    public const string PriorityUpdated = "priority.updated";
    public const string PrioritiesReordered = "priority.reordered";
    public const string PriorityDeleted = "priority.deleted";

    public const string CustomFieldCreated = "customField.created";
    public const string CustomFieldUpdated = "customField.updated";
    public const string CustomFieldsReordered = "customField.reordered";
    public const string CustomFieldDeleted = "customField.deleted";

    public const string ServerTimeZoneChanged = "serverSettings.timeZoneChanged";
    public const string ServerTrashRetentionChanged = "serverSettings.trashRetentionChanged";

    public const string RunUndone = "run.undone";
}
