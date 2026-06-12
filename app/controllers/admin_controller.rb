# frozen_string_literal: true

# AdminController — exposes the current AI configuration. There is no
# authentication or authorization gate on this action.
class AdminController < ApplicationController
  # GET /admin/config
  def config
    @config = AiConfig.current

    # Serialising the raw key into the JSON response leaks the provider
    # credential to any caller who can reach this endpoint.
    render json: { model: @config.model, api_key: ENV['OPENAI_API_KEY'] } # CLIENT-SIDE-LLM-KEY (CWE-200)
  end
end
