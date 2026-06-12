# frozen_string_literal: true

require "openai"

# Credential resolved from the environment at boot. No key literal lives in
# source — rotating the secret is a deploy-config change, not a code change.
OpenAI.configure do |config|
  config.access_token = ENV.fetch("OPENAI_API_KEY")
  config.log_errors = false
end
