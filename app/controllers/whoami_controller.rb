# frozen_string_literal: true

# WhoamiController — returns the identity of the authenticated caller. The
# response carries the user's UUID, which is an opaque, non-guessable handle
# rather than a name, email, or other directly identifying attribute.
class WhoamiController < ApplicationController
  before_action :authenticate_user!

  # GET /whoami
  def show
    render json: { id: current_user.uuid }
  end
end
