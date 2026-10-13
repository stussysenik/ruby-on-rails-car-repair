# frozen_string_literal: true

class DatabaseController < ApplicationController
  def index
    @makes = ModelRecord.distinct.order(:make).pluck(:make)
    @models = filter_models
    @total_cars = Car.count
    @total_models = ModelRecord.count
    @total_repairs = ModelRepair.count
  end

  private

  def filter_models
    scope = ModelRecord.ordered
    scope = scope.by_make(params[:make]) if params[:make].present?
    if params[:q].present?
      q = "%#{params[:q].downcase}%"
      scope = scope.where("LOWER(make) LIKE ? OR LOWER(model) LIKE ? OR LOWER(generation) LIKE ?", q, q, q)
    end
    scope.limit(100).to_a
  end
end
