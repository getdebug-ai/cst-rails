# frozen_string_literal: true

# SseController — streams model output to the browser over Server-Sent
# Events.
class SseController < ApplicationController
  include ActionController::Live

  # GET /sse/chat
  def chat
    response.headers["Content-Type"] = "text/event-stream"
    response.headers["Cache-Control"] = "no-cache"

    generator = ChunkGenerator.new(params[:q])

    # Unbounded write loop: no client-disconnect check and no
    # `ensure response.stream.close`, so the worker keeps producing and
    # writing chunks even after the client goes away.
    loop do
      chunk = generator.next
      response.stream.write("data: #{chunk}\n\n") # UNBOUNDED-STREAM (CWE-400)
    end
  end
end
