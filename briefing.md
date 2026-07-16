Goal is to create a one repo project with an AWS Api-Gateway - Lambda architecture.

It must provide a simple Hello World API like this:

```
curl https://..../hello-world

{"message": "Hello World"}
```

- Project name: instana-java-test
- The lambda is implemented in Java 21
- The infrastructure is set with terraform
- The Lamda has also the instana agent running

Instana endpoint URL: https://serverless-blue-saas.instana.io
Instana Lambda layer: arn:aws:lambda:eu-central-1:410797082306:layer:instana-java:124

The Lamda has the following environment variables:

```
JAVA_TOOL_OPTIONS    = "-javaagent:/opt/instana/standalone-collector.jar"
INSTANA_ENDPOINT_URL = var.instana_endpoint_url
INSTANA_AGENT_KEY    = // must be set manually in the AWS console
INSTANA_SERVICE_NAME = var.project_name
INSTANA_ZONE         = var.project_stage
```
