namespace Weaver.Domain;

/// <summary>What kind of thing an <see cref="AdminAuditEntry"/> changed. Stored, so never rename one.</summary>
public static class AdminAuditTargetType
{
    public const string User = "user";
    public const string Agent = "agent";
    public const string Space = "space";
    public const string Status = "status";
    public const string Type = "type";
    public const string Priority = "priority";
    public const string CustomField = "customField";
    public const string ServerSettings = "serverSettings";

    /// <summary>An agent run, identified by the agent's account; the run id is the target's name.</summary>
    public const string Run = "run";

    public static string ForAccount(UserKind kind) => kind == UserKind.Agent ? Agent : User;
}
