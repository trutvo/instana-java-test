output "hello_world_url" {
  description = "URL of the hello-world endpoint"
  value       = "${aws_apigatewayv2_api.this.api_endpoint}/hello-world"
}

output "lambda_function_name" {
  value = aws_lambda_function.hello_world.function_name
}
