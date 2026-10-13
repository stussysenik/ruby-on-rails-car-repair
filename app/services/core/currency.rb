# frozen_string_literal: true

module Core
  # Currency conversion. Static ECB-approximate rates (offline-safe).
  # Port of src/core/currency.ts.
  class Currency
    CURRENCIES = %w[CZK EUR USD GBP].freeze
    RATES = { "CZK" => 1, "EUR" => 25.2, "USD" => 22.8, "GBP" => 29.5 }.freeze
    SYMBOLS = { "CZK" => "Kc", "EUR" => "€", "USD" => "$", "GBP" => "£" }.freeze

    def self.convert_from_czk(amount_czk, target)
      return amount_czk if target == "CZK"
      (amount_czk / RATES[target]).round
    end

    def self.format(amount, currency)
      formatted = amount.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1 ').reverse
      sym = SYMBOLS[currency]
      currency == "CZK" ? "#{formatted} #{sym}" : "#{sym}#{formatted}"
    end

    def self.convert_and_format(amount_czk, target)
      format(convert_from_czk(amount_czk, target), target)
    end
  end
end
