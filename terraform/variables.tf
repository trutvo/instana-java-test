variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Name of the project, used for naming resources and as the Instana service name"
  type        = string
  default     = "instana-java-test"
}

variable "project_stage" {
  description = "Deployment stage/environment, used as the Instana zone"
  type        = string
  default     = "dev"
}

variable "instana_endpoint_url" {
  description = "Instana endpoint URL for the serverless agent"
  type        = string
  default     = "https://serverless-blue-saas.instana.io"
}

variable "instana_agent_key" {
  description = "Instana agent key. Must be set manually (e.g. via TF_VAR_instana_agent_key or in the AWS console after deploy)"
  type        = string
  sensitive   = true
  default     = ""
}

variable "instana_lambda_layer_arn" {
  description = "ARN of the Instana Java Lambda layer"
  type        = string
  default     = "arn:aws:lambda:eu-central-1:410797082306:layer:instana-java:124"
}
