# frozen_string_literal: true

class ActivityController < ApplicationController
  # Activity is derived from the client-side garage cookie. The server resolves
  # the saved ids to car records; the client enriches with timestamps/verdicts.
  def index
    ids = garage_ids
    @cars = ids.empty? ? [] : Car.feed.select { |c| ids.include?(c.id) }
  end
end
