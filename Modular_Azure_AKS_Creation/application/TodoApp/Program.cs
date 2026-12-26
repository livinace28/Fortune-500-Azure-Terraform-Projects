
using Azure.Data.Tables;
using Azure.Identity;
using TodoApp.Models;
using TodoApp.Services;

var builder = WebApplication.CreateBuilder(args);

var storageAccountName =
    builder.Configuration["StorageAccountName"]
    ?? throw new InvalidOperationException(
        "StorageAccountName configuration is missing.");

var tableServiceUri = new Uri(
    $"https://{storageAccountName}.table.core.windows.net");

builder.Services.AddSingleton(
    new TableServiceClient(
        tableServiceUri,
        new DefaultAzureCredential()));

builder.Services.AddSingleton<TodoStorageService>();

var app = builder.Build();

app.MapGet("/health", () =>
    Results.Ok(new { status = "Healthy" }));

app.MapGet("/api/todos", async (TodoStorageService service) =>
    Results.Ok(await service.GetAllAsync()));

app.MapGet("/api/todos/{id}", async (
    string id,
    TodoStorageService service) =>
{
    var item = await service.GetByIdAsync(id);

    return item is null
        ? Results.NotFound()
        : Results.Ok(item);
});

app.MapPost("/api/todos", async (
    TodoItem item,
    TodoStorageService service) =>
{
    if (string.IsNullOrWhiteSpace(item.Title))
        return Results.BadRequest("Title is required.");

    var created = await service.CreateAsync(item);

    return Results.Created(
        $"/api/todos/{created.RowKey}",
        created);
});

app.MapPut("/api/todos/{id}", async (
    string id,
    TodoItem item,
    TodoStorageService service) =>
{
    if (string.IsNullOrWhiteSpace(item.Title))
        return Results.BadRequest("Title is required.");

    var updated = await service.UpdateAsync(id, item);

    return updated
        ? Results.NoContent()
        : Results.NotFound();
});

app.MapDelete("/api/todos/{id}", async (
    string id,
    TodoStorageService service) =>
{
    var deleted = await service.DeleteAsync(id);

    return deleted
        ? Results.NoContent()
        : Results.NotFound();
});

app.Run();
