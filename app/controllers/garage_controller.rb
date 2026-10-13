# frozen_string_literal: true

class GarageController < ApplicationController
  include Feed

  def index
    # The garage is client-side; resolve the saved ids against the catalog.
    ids = garage_ids
    cars = ids.empty? ? [] : Car.feed.select { |c| ids.include?(c.id) }
    @cars = Core::Sort.sort_cars(cars, params[:sort] || "deal", "asc")
    @count = @cars.size
  end
end
