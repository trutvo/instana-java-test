data "aws_caller_identity" "current" {}

resource "aws_iam_role" "lambda_exec" {
  name = "${var.project_name}-${var.project_stage}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "hello_world" {
  function_name = "${var.project_name}-${var.project_stage}-hello-world"
  role          = aws_iam_role.lambda_exec.arn
  handler       = "com.instanajavatest.lambda.HelloWorldHandler::handleRequest"
  runtime       = "java21"

  filename         = "${path.module}/../lambda/target/hello-world-lambda.jar"
  source_code_hash = filebase64sha256("${path.module}/../lambda/target/hello-world-lambda.jar")

  timeout     = 15
  memory_size = 512

  layers = [var.instana_lambda_layer_arn]

  environment {
    variables = {
      JAVA_TOOL_OPTIONS    = "-javaagent:/opt/instana/standalone-collector.jar"
      INSTANA_ENDPOINT_URL = var.instana_endpoint_url
      INSTANA_SERVICE_NAME = var.project_name
      INSTANA_ZONE         = var.project_stage
    }
  }

  # INSTANA_AGENT_KEY must be set manually in the AWS console after deploy.
  # Terraform ignores changes to the environment block so that manual edit
  # is not reverted on subsequent applies.
  lifecycle {
    ignore_changes = [environment]
  }

  depends_on = [aws_iam_role_policy_attachment.lambda_basic_execution]
}

resource "aws_cloudwatch_log_group" "hello_world" {
  name              = "/aws/lambda/${aws_lambda_function.hello_world.function_name}"
  retention_in_days = 14
}

resource "aws_apigatewayv2_api" "this" {
  name          = "${var.project_name}-${var.project_stage}"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_apigatewayv2_integration" "hello_world" {
  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.hello_world.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "hello_world" {
  api_id    = aws_apigatewayv2_api.this.id
  route_key = "GET /hello-world"
  target    = "integrations/${aws_apigatewayv2_integration.hello_world.id}"
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.hello_world.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/*/*"
}
