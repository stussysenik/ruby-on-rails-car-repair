# frozen_string_literal: true

module Core
  # Derive atomic powertrain + engineering properties for a vehicle.
  # Deterministic: pure function of the car record. Port of src/core/atomic.ts.
  class Atomic
    attr_reader :engine, :timing, :induction, :drivetrain, :transmission_spec,
                :is_chain, :is_na, :is_turbo, :is_hybrid, :is_fewest_parts,
                :simplicity_score, :diy_score

    def initialize(car)
      @car = car
      note = (car.try(:timeless_note) || "").downcase
      trim = (car.try(:trim) || "").downcase
      make = car.try(:make) || ""
      fuel = (car.try(:fuel) || "").downcase
      model = (car.try(:model) || "").downcase

      @engine = derive_engine(note, trim, make, model)
      @is_chain = derive_chain(note, make)
      @timing = @is_chain ? "Lifetime Timing Chain" : "Belt-Driven (Service Interval)"
      @is_hybrid = trim.include?("hybrid") || trim.include?("300h") || note.include?("hybrid")
      @is_turbo = derive_turbo(trim, note)
      @induction = @is_hybrid ? "Atkinson Hybrid + eCVT" : (@is_turbo ? "Exhaust Turbocharged" : "Naturally Aspirated (NA)")
      @drivetrain = derive_drivetrain(trim, make)
      @transmission_spec = derive_transmission(trim)
      @is_na = !@is_turbo && !@is_hybrid
      @diy_score = derive_diy
      @simplicity_score = derive_simplicity
      @is_fewest_parts = @is_na && @is_chain
    end

    private

    def derive_engine(note, trim, make, model)
      car = @car
      if note.include?("2gr-fe") || (trim.include?("350") && make == "Lexus")
        "Toyota 2GR-FE 3.5L V6"
      elsif note.include?("vk45de") || (model.include?("fx") && make == "Infiniti")
        "Nissan VK45DE 4.5L V8"
      elsif note.include?("k24") || (trim.include?("2.4") && make == "Honda")
        "Honda K24 2.4L i-VTEC"
      elsif note.include?("n54") || trim.include?("n54")
        "BMW N54 3.0L Twin-Turbo Inline-6"
      elsif note.include?("skyactiv") || (trim.include?("skyactiv") && make == "Mazda")
        "Mazda Skyactiv-G 2.0L"
      elsif note.include?("2ar") || (trim.include?("300h") && make == "Lexus")
        "Toyota 2AR-FXE 2.5L Hybrid"
      elsif trim.include?("1.4 tsi") || trim.include?("1.4 tfsi")
        "VW EA211 1.4 TSI Turbo"
      elsif trim.include?("2.0 tdi")
        "VW EA288 2.0 TDI Turbo Diesel"
      elsif trim.include?("b47") || trim.include?("520d")
        "BMW B47 2.0L Turbo Diesel"
      elsif trim.include?("d4") && make == "Volvo"
        "Volvo D4 Drive-E 2.0L Diesel"
      elsif trim.include?("puretech")
        "PSA PureTech 1.2/1.6 Turbo"
      elsif trim.include?("ecoboost")
        "Ford EcoBoost 1.0/1.5 Turbo"
      elsif trim.include?("1.6 gdi")
        "Hyundai/Kia Gamma 1.6 GDI"
      elsif trim.include?("1.4 mpi")
        "Hyundai/Kia Kappa 1.4 MPI"
      elsif trim.include?("1.2 dig-t") || trim.include?("1.6 dci")
        "Renault-Nissan Energy Engine"
      elsif trim.include?("1.6 i-dtec")
        "Honda EarthDreams 1.6 i-DTEC"
      elsif trim.include?("3.0 td6")
        "Jaguar-Land Rover AJD-V6 3.0D"
      elsif note.include?("flat-6") || (model.include?("911") && make == "Porsche")
        "Porsche MA1 Flat-6 3.8L"
      elsif car.trim.present?
        car.trim
      else
        "#{car.make} #{car.fuel}"
      end
    end

    def derive_chain(note, make)
      note.include?("timing chain") || note.include?("chain") ||
        %w[Lexus BMW Mercedes-Benz Genesis Infiniti Porsche Mazda].include?(make) ||
        (%w[Toyota Honda Nissan Hyundai Kia].include?(make) && @car.year.to_i >= 2006)
    end

    def derive_turbo(trim, note)
      trim.include?("turbo") || trim.include?("tsi") || trim.include?("tfsi") ||
        trim.include?("tdi") || trim.include?("dci") || trim.include?("puretech") ||
        trim.include?("ecoboost") || trim.include?("tce") || trim.include?("n54") ||
        @car.fuel == "diesel"
    end

    def derive_drivetrain(trim, make)
      is_awd = trim.include?("awd") || trim.include?("xdrive") || trim.include?("4motion") ||
               trim.include?("quattro") || trim.include?("4wd") || trim.include?("e-four") ||
               @car.body_type == "suv"
      return "All-Wheel Drive (AWD)" if is_awd
      return "Rear-Wheel Drive (RWD)" if %w[BMW Mercedes-Benz Genesis Alfa Romeo Porsche].include?(make)

      "Front-Wheel Drive (FWD)"
    end

    def derive_transmission(trim)
      return "eCVT Planetary Split" if @is_hybrid
      car_trans = @car.transmission.to_s.downcase
      return "Dual-Clutch (DSG/DCT)" if car_trans.include?("dsg") || trim.include?("s tronic")
      return "Manual Transmission" if car_trans.include?("manual")
      return "Continuously Variable (CVT)" if trim.include?("cvt")

      "Torque-Converter Automatic"
    end

    def derive_diy
      score = 8
      score -= 2 if @is_turbo
      score -= 1 if @is_hybrid
      score -= 3 if %w[Porsche Land Rover Jaguar].include?(@car.make)
      score += 2 if @is_chain && !@is_turbo
      score -= 1 if @transmission_spec.include?("Dual-Clutch")
      [ [ score, 3 ].max, 10 ].min
    end

    def derive_simplicity
      score = 5
      score += 3 if @is_na
      score += 2 if @is_chain
      score += 1 if @transmission_spec.include?("Manual")
      score -= 2 if @is_turbo
      [ [ score, 1 ].max, 10 ].min
    end
  end
end
