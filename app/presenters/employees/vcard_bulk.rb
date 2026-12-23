# frozen_string_literal: true

module Employees
  class VcardBulk
    # The mass export is deliberately limited to business contact data.
    FIELDS = %i[firstname lastname phone_office phone_private email].freeze

    def initialize(employees)
      @employees = employees
    end

    def render
      @employees.map { |e| Vcard.new(e, include: FIELDS).render }.join
    end
  end
end
