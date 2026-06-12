# frozen_string_literal: true

require "openai"

# Hardcoded provider credential checked into source control. Anyone with
# read access to the repo (or its history) gets a live key.
OPENAI_API_KEY = "sk-proj-Rb4mT8xQ2vLpZ9wK7nHdF3jYcA6sEoU1iGbMrTq" # CLIENT-SIDE-LLM-KEY (CWE-798)

OpenAI.configure do |config|
  config.access_token = OPENAI_API_KEY
  config.log_errors = true
end
