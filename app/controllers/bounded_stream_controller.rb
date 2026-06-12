# frozen_string_literal: true

# BoundedStreamController — streams model output over SSE. Unlike the naive
# streaming controller, this one closes the stream in an ensure block and
# stops once a wall-clock deadline passes, so the write loop terminates.
class BoundedStreamController < ApplicationController
  include ActionController::Live

  # Generous-but-finite upper bound on a single stream.
  MAX_DURATION = 60 # seconds

  # GET /bounded_stream/chat
  def chat
    response.headers["Content-Type"] = "text/event-stream"
    response.headers["Cache-Control"] = "no-cache"

    generator = ChunkGenerator.new(params[:q])
    deadline = Time.now + MAX_DURATION

    begin
      loop do
        break if Time.now > deadline

        chunk = generator.next
        break if chunk.nil?

        response.stream.write("data: #{chunk}\n\n")
      end
    ensure
      response.stream.close
    end
  end
end
