# instana-java-test

Hello World API on AWS API Gateway (HTTP API) + Lambda (Java 21), instrumented with the Instana Java Lambda agent, provisioned with Terraform.

## Structure

- `lambda/` — Maven project, Java 21 Lambda handler returning `{"message": "Hello World"}`
- `terraform/` — Terraform config: Lambda function, IAM role, API Gateway HTTP API + route `GET /hello-world`

## Build

```
cd lambda
mvn clean package
```

This produces `lambda/target/hello-world-lambda.jar`, which Terraform packages as the Lambda deployment artifact.

## Deploy

```
cd terraform
terraform init
terraform apply
```

Defaults: `aws_region = eu-central-1`, `project_name = instana-java-test`, `project_stage = dev`. Override with `-var` or a `*.tfvars` file as needed.

After the first apply, set `INSTANA_AGENT_KEY` manually on the Lambda function in the AWS console (Terraform intentionally does not manage this variable and ignores changes to the environment block, so the manual value won't be overwritten by later `terraform apply` runs).

## Test

```
curl https://<api-endpoint>/hello-world
```

The API endpoint is printed as the `hello_world_url` Terraform output after apply.

## Findings: Instana agent init time impact

Test to measure the Instana agent initialization overhead on a Java Lambda cold start.

- Without the agent activated (`INSTANA_AGENT_KEY` not set): cold start init took **~1 second**.
- With the agent activated (`INSTANA_AGENT_KEY` set): cold start init took **~8 seconds** (~7 seconds extra for agent initialization).

### Run 1 — without `INSTANA_AGENT_KEY` set

```
2026-07-16T07:03:38.872Z INIT_START Runtime Version: java:21.v73 Runtime Version ARN: arn:aws:lambda:eu-central-1::runtime:049112e1106c9dfaec0620487c44c0c603787f57f369cbeb79e442fca82d8593
2026-07-16T07:03:38.893Z Picked up JAVA_TOOL_OPTIONS: -javaagent:/opt/instana/standalone-collector.jar
2026-07-16T07:03:39.074Z [Instana] - DEBUG - Logger not set from configuration, initialising default DEBUG logger.
2026-07-16T07:03:39.615Z START RequestId: 56ac2c37-0f53-4eaa-a7fe-132b40f9a188 Version: $LATEST
2026-07-16T07:03:39.812Z END RequestId: 56ac2c37-0f53-4eaa-a7fe-132b40f9a188
```

### Run 2 — with `INSTANA_AGENT_KEY` set (7 seconds extra for agent initialization)

```
2026-07-16T08:12:48.334Z INIT_START Runtime Version: java:21.v73 Runtime Version ARN: arn:aws:lambda:eu-central-1::runtime:049112e1106c9dfaec0620487c44c0c603787f57f369cbeb79e442fca82d8593
2026-07-16T08:12:48.353Z Picked up JAVA_TOOL_OPTIONS: -javaagent:/opt/instana/standalone-collector.jar
2026-07-16T08:12:48.506Z    [Instana] - DEBUG - Logger not set from configuration, initialising default DEBUG logger.
2026-07-16T08:12:55.399Z Instana standalone agent installation finished (uptime: 7047 ms)
2026-07-16T08:12:55.844Z START RequestId: 20394c41-0fb8-4640-8e48-fe2d513f68c0 Version: $LATEST
2026-07-16T08:12:55.999Z END RequestId: 20394c41-0fb8-4640-8e48-fe2d513f68c0
```
