# frozen_string_literal: true

require 'test_helper'

module Expenses
  class PdfExportTest < ActiveSupport::TestCase
    test 'renders every page of a pdf receipt without errors' do
      expense = expenses(:pending)
      expense.receipt.attach(
        io: Rails.root.join('test/fixtures/files/two-pages.pdf').open,
        filename: 'receipt.pdf',
        content_type: 'application/pdf'
      )
      export = PdfExport.new([expense.id])
      export.define_singleton_method(:add_receipt_adding_errors) { |error, _| raise error }

      export.build

      assert_equal 2, export.pdf.page_count
    end
  end
end
