# terraform {
#   required_providers {
#     anthropic = { source = "anthropics/anthropic" }
#   }
# }

# variable "organization_id" { type = string }

# provider "anthropic" {
#   organization_id = var.organization_id
# }

# resource "anthropic_beta_environment" "sandbox" {
#   name   = "quickstart"
#   config = { cloud = { networking = { limited = { allow_package_managers = true } } } }
# }

# resource "anthropic_beta_agent" "assistant" {
#   name   = "quickstart-assistant"
#   model  = { id = "claude-opus-5-5" }
#   system = "You are a concise, careful assistant."
#   tools = [{ agent_toolset_20260401 = { configs = [
#     { web_search = { enabled = false } },
#     { web_fetch = { enabled = false } },
#   ] } }]
# }

# output "agent_id" { value = anthropic_beta_agent.assistant.id }
# output "environment_id" { value = anthropic_beta_environment.sandbox.id }

#========================================using gcp=======================================

# terraform {
#   required_providers {
#     google = {
#       source  = "hashicorp/google"
#       version = ">= 5.28.0"
#     }
#   }
# }

# variable "project_id" { type = string }
# variable "gemini_api_key" { type = string }

# provider "google" {
#   # If you have gcloud configured locally, it will automatically use the default credentials
#   # If not, you need to run `gcloud auth application-default login` first
# }

# # Deploy a basic Agent runtime resource using Gemini
# resource "google_vertex_ai_reasoning_engine" "free_agent" {
#   display_name = "free-gemini-agent"
#   description  = "Deployed via Terraform using Gemini free tier"
#   project      = var.project_id
#   region       = "us-central1"

#   spec {
#     agent_framework = "google-adk"
#     package_spec {
#       python_version        = "3.11"
#       # Here you need a pre-packaged agent code package, for testing you can temporarily leave it empty or use a placeholder
#       # For actual deployment, you need to upload agent code to GCS first, refer to Google official documentation
#       pickle_object_gcs_uri = "gs://your-bucket/agent.pkl"
#       requirements_gcs_uri  = "gs://your-bucket/requirements.txt"
#     }
#   }
# }


terraform {
  required_providers {
    local = {
      source = "hashicorp/local"
    }
    null = {
      source = "hashicorp/null"
    }
  }
}

# 1. Write an Agent configuration file (simulating the system prompt from your PDF)
resource "local_file" "agent_prompt" {
  content  = <<-EOT
    You are a concise, careful assistant.
    You are now running locally on Ollama, using the llama3.2:3b model.
    Please answer the user's question in one sentence.
  EOT
  filename = "${path.module}/agent_system_prompt.txt"
}

# 2. Use Terraform to verify the Ollama service is alive
resource "null_resource" "check_ollama" {
  provisioner "local-exec" {
    command = "curl -s http://localhost:11434/api/tags | findstr llama3.2"
  }
}
