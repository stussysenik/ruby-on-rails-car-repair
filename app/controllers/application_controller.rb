# frozen_string_literal: true

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :garage_ids

  private

  # Garage (saved picks) is stored client-side; the server only reads the
  # id list from the `garage` cookie to power the "saved" preset.
  def garage_ids
    JSON.parse(cookies[:garage] || "[]")
  rescue JSON::ParserError
    []
  end
end
