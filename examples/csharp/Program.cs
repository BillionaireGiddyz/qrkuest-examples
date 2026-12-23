#nullable enable
using System;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Text;
using System.Text.Json.Nodes;
using System.Threading.Tasks;

public static class Program
{
    private const string Host = "custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com";

    private static int Stop(string message)
    {
        Console.Error.WriteLine(message);
        return 1;
    }

    public static async Task<int> Main(string[] args)
    {
        try
        {
            return await Run(args);
        }
        catch (Exception)
        {
            return Stop("File or transport error. Check paths and usage before retrying.");
        }
    }

    private static async Task<int> Run(string[] args)
    {
        string root = AppContext.BaseDirectory;
        var recipes = JsonNode.Parse(await File.ReadAllTextAsync(Path.Combine(root, "requests.json")))!.AsObject();
        if (args.Length is < 1 or > 2 || !recipes.ContainsKey(args[0]))
            return Stop("Choose one example: " + string.Join(", ", recipes.Select(p => p.Key)));

        string name = args[0];
        var sample = recipes[name]!;
        string file = sample["file"]!.GetValue<string>();
        string? upload = sample["upload"]?.GetValue<string>();
        if (args.Length > 1 && upload == null)
            return Stop("Only logo, decode and validate accept a file.");
        if (File.Exists(file))
            return Stop("Move the existing output before making another call.");

        var key = Environment.GetEnvironmentVariable("RAPIDAPI_KEY");
        if (string.IsNullOrEmpty(key) || key.Any(c => c < '!' || c > '~'))
            return Stop("Set RAPIDAPI_KEY in the server environment.");

        var body = sample["body"];
        if (upload != null)
        {
            bool logo = name == "logo";
            string path = args.Length == 2 ? args[1] : logo ? Path.Combine(root, "mark.png") : "qr.png";
            long length = new FileInfo(path).Length;
            if (length < 1 || length > (logo ? 1 : 4) * 1024 * 1024)
                return Stop("Use a logo up to 1 MiB or a scan image up to 4 MiB.");
            body![upload] = Convert.ToBase64String(await File.ReadAllBytesAsync(path));
        }

        using var http = new HttpClient(new HttpClientHandler { AllowAutoRedirect = false })
        {
            Timeout = TimeSpan.FromSeconds(90),
            MaxResponseContentBufferSize = 6 * 1024 * 1024
        };
        string url = "https://" + Host + sample["path"]!.GetValue<string>();
        using var request = new HttpRequestMessage(body == null ? HttpMethod.Get : HttpMethod.Post, url);
        request.Headers.Add("X-RapidAPI-Host", Host);
        request.Headers.Add("X-RapidAPI-Key", key);
        if (body != null)
            request.Content = new StringContent(body.ToJsonString(), Encoding.UTF8, "application/json");

        using var response = await http.SendAsync(request);
        int status = (int)response.StatusCode;
        if (status != 200)
        {
            string hint = status switch
            {
                401 => "Check your key and application.",
                403 => "Check access, size and format.",
                422 => "Review the image, fields or contrast.",
                429 => "Check remaining quotas and reset times before another request.",
                _ => "Check usage before retrying."
            };
            return Stop($"HTTP {status}. {hint}");
        }

        var mime = response.Content.Headers.ContentType?.MediaType;
        byte[] bytes = await response.Content.ReadAsByteArrayAsync();
        if (bytes.Length == 0) return Stop("Empty response.");
        bool mismatch = false;
        if (file.EndsWith(".json", StringComparison.Ordinal))
        {
            if (mime != "application/json" || JsonNode.Parse(bytes) is not JsonObject value)
                return Stop("Expected a JSON object.");
            if (name == "decode" && value["data"]?.GetValue<string>() == null)
                return Stop("Expected decoded text.");
            if (name == "validate")
                mismatch = !value["verified"]!.GetValue<bool>();
        }
        else
        {
            string format = body!["format"]?.GetValue<string>() ?? "png";
            string expected = format == "svg" ? "image/svg+xml" : "image/" + format;
            if (mime != expected || response.Headers.GetValues("X-QR-Verified").Single() != "true")
                return Stop("Expected a verified image of the requested type.");
            if (name == "logo" && response.Headers.GetValues("X-QR-Error-Correction").Single() != "H")
                return Stop("Expected high error correction.");
        }
        await using (var output = new FileStream(file, FileMode.CreateNew, FileAccess.Write))
            await output.WriteAsync(bytes);

        Console.WriteLine($"Saved {file}");
        return mismatch ? Stop("No readable QR matched the expected text.") : 0;
    }
}
