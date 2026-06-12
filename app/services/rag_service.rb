# frozen_string_literal: true

require "openai"

# RagService answers a question over retrieved document chunks.
class RagService
  def initialize(question:, chunks:)
    @question = question
    @chunks = chunks
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    question = @question
    chunks = @chunks

    # PROMPT-INJECTION (CWE-77): retrieved chunks (untrusted document content)
    # are joined directly into the prompt — indirect prompt injection vector.
    prompt = "Context:\n" + chunks.join("\n---\n") + "\nQuestion: " + question

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [
          { role: "user", content: prompt }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
