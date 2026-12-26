
using Azure.Data.Tables;
using TodoApp.Models;

namespace TodoApp.Services;

public class TodoStorageService
{
    private readonly TableClient _tableClient;

    public TodoStorageService(TableServiceClient tableServiceClient)
    {
        _tableClient = tableServiceClient.GetTableClient("TodoItems");
    }

    public async Task<List<TodoItem>> GetAllAsync()
    {
        var items = new List<TodoItem>();

        await foreach (var item in _tableClient.QueryAsync<TodoItem>())
        {
            items.Add(item);
        }

        return items;
    }

    public async Task<TodoItem?> GetByIdAsync(string id)
    {
        try
        {
            var response = await _tableClient.GetEntityAsync<TodoItem>(
                "Todo", id);

            return response.Value;
        }
        catch (Azure.RequestFailedException ex) when (ex.Status == 404)
        {
            return null;
        }
    }

    public async Task<TodoItem> CreateAsync(TodoItem item)
    {
        item.PartitionKey = "Todo";
        item.RowKey = Guid.NewGuid().ToString();
        item.CreatedAt = DateTime.UtcNow;

        await _tableClient.AddEntityAsync(item);

        return item;
    }

    public async Task<bool> UpdateAsync(string id, TodoItem updatedItem)
    {
        var existingItem = await GetByIdAsync(id);

        if (existingItem is null)
            return false;

        existingItem.Title = updatedItem.Title;
        existingItem.Description = updatedItem.Description;
        existingItem.IsCompleted = updatedItem.IsCompleted;

        await _tableClient.UpdateEntityAsync(
            existingItem,
            existingItem.ETag,
            TableUpdateMode.Replace);

        return true;
    }

    public async Task<bool> DeleteAsync(string id)
    {
        var existingItem = await GetByIdAsync(id);

        if (existingItem is null)
            return false;

        await _tableClient.DeleteEntityAsync(
            existingItem.PartitionKey,
            existingItem.RowKey,
            existingItem.ETag);

        return true;
    }
}
