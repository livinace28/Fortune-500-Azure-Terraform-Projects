
using Azure;
using Azure.Data.Tables;

namespace TodoApp.Models;

public class TodoItem : ITableEntity
{
    public string PartitionKey { get; set; } = "Todo";

    public string RowKey { get; set; } = Guid.NewGuid().ToString();

    public string Title { get; set; } = string.Empty;

    public string? Description { get; set; }

    public bool IsCompleted { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTimeOffset? Timestamp { get; set; }

    public ETag ETag { get; set; }
}
