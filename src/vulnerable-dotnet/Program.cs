using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;
using Newtonsoft.Json;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

// adds the command endpoint only when the deployment sets a token, so that the image is not open to anyone by default
var commandToken = Environment.GetEnvironmentVariable("COMMAND_TOKEN");
var commandEnabled = !string.IsNullOrEmpty(commandToken);

// serializes with Newtonsoft.Json, so that the vulnerable package is loaded at run time
app.MapGet("/", () => Results.Content(JsonConvert.SerializeObject(new
{
    runtime = Environment.Version.ToString(),
    newtonsoftJson = typeof(JsonConvert).Assembly.GetName().Version?.ToString(),
    commandEndpoint = commandEnabled,
}), "application/json"));

if (commandEnabled)
{
    var expected = Encoding.UTF8.GetBytes(commandToken!);

    // runs a shell command as a child of the app, so that the Sensor traces it as it would trace a remote code execution
    app.MapPost("/command", async (HttpRequest request) =>
    {
        var given = Encoding.UTF8.GetBytes(request.Headers["X-Command-Token"].ToString());
        if (!CryptographicOperations.FixedTimeEquals(given, expected))
        {
            return Results.StatusCode(StatusCodes.Status403Forbidden);
        }

        var command = await new StreamReader(request.Body).ReadToEndAsync();
        var startInfo = new ProcessStartInfo("/bin/sh")
        {
            RedirectStandardOutput = true,
            RedirectStandardError = true,
        };
        startInfo.ArgumentList.Add("-c");
        startInfo.ArgumentList.Add(command);

        using var process = Process.Start(startInfo)!;
        // reads both streams at the same time, because a full stderr pipe blocks a process whose stdout is read first
        var output = process.StandardOutput.ReadToEndAsync();
        var error = process.StandardError.ReadToEndAsync();
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(30));
        try
        {
            await process.WaitForExitAsync(timeout.Token);
        }
        catch (OperationCanceledException)
        {
            process.Kill(entireProcessTree: true);
            return Results.Text("timeout after 30 s\n", statusCode: StatusCodes.Status504GatewayTimeout);
        }

        return Results.Text($"exit {process.ExitCode}\n{await output}{await error}");
    });
}

app.Run();
