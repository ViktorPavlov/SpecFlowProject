using System.Net;
using Microsoft.Extensions.Configuration;
using Reqnroll;
using Shouldly;

namespace BetAcceptance.Tests.StepDefinitions;

[Binding]
public sealed class SmokeSteps
{
    private HttpStatusCode _statusCode;

    [When(@"^I call the health endpoint$")]
    public async Task WhenICallTheHealthEndpoint()
    {
        var configuration = new ConfigurationBuilder()
            .SetBasePath(AppContext.BaseDirectory)
            .AddJsonFile("appsettings.json", optional: false)
            .AddEnvironmentVariables()
            .Build();

        var baseUrl = configuration["Api:BaseUrl"] ?? "http://localhost:8080";

        using var client = new HttpClient { BaseAddress = new Uri(baseUrl) };
        var response = await client.GetAsync("/health");
        _statusCode = response.StatusCode;
    }

    [Then(@"^the response status code should be (\d+)$")]
    public void ThenTheResponseStatusCodeShouldBe(int expected)
    {
        ((int)_statusCode).ShouldBe(expected);
    }
}
