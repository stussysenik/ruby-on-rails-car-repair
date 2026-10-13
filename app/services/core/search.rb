# frozen_string_literal: true

module Core
  # Dependency-free fuzzy search. Port of src/core/search.ts.
  # Scores how well a query matches a string by subsequence contiguity.
  # Returns 0.0..1.0.
  class Search
    def self.fuzzy_match(query, text)
      q = query.to_s.downcase.strip
      t = text.to_s.downcase
      return 1.0 if q.empty?
      return 0.0 if q.length > t.length

      idx = t.index(q)
      if idx
        at_boundary = idx.zero? || boundary?(t[idx - 1])
        pos_bonus = 1.0 - idx.to_f / (t.length + 1)
        return 0.9 + (at_boundary ? 0.1 : 0) * 0.5 + pos_bonus * 0.05
      end

      qi = 0
      score = 0.0
      prev_match_idx = -2
      matches = []

      t.each_char.with_index do |ch, ti|
        break if qi >= q.length
        next unless ch == q[qi]

        matches << ti
        score += if ti == prev_match_idx + 1
                   0.15
        else
                   0.0
        end
        score += 0.1 if ti.zero? || boundary?(t[ti - 1])
        prev_match_idx = ti
        qi += 1
      end

      return 0.0 if qi < q.length

      span = matches.last - matches.first + 1
      compactness = q.length.to_f / span
      position_penalty = matches.first.to_f / (t.length + 1)
      raw = 0.45 + score * 0.5 + compactness * 0.2 - position_penalty * 0.1
      [ [ raw, 0.89 ].min, 0.05 ].max
    end

    def self.fuzzy_filter(cars, query)
      q = query.to_s.strip
      return cars if q.empty?

      scored = []
      cars.each do |c|
        atomic = Atomic.new(c)
        haystack = [ c.make, c.model, c.try(:trim).to_s, c.try(:timeless_note).to_s,
                    c.body_type.to_s, atomic.engine, c.try(:location_name).to_s ].join(" ")
        score = fuzzy_match(q, haystack)
        scored << [ c, score ] if score > 0
      end
      scored.sort_by { |_, s| -s }.map(&:first)
    end

    def self.boundary?(ch)
      ch == " " || ch == "-" || ch == "/" || ch == "(" || ch == ","
    end

    private_class_method :boundary?
  end
end
