Feature: Smoke

  A minimal check that the stack is up and the test project is wired correctly.

  Scenario: The service is healthy
    When I call the health endpoint
    Then the response status code should be 200
