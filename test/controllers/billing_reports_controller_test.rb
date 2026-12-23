# frozen_string_literal: true

#  Copyright (c) 2006-2017, Puzzle ITC GmbH. This file is part of
#  PuzzleTime and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/puzzle/puzzletime.

require 'test_helper'

class BillingReportsControllerTest < ActionController::TestCase
  setup :login

  test 'GET index csv exports csv file' do
    orders(:puzzletime).update_column(:closed_at, Date.new(2006, 12, 31))

    get :index, format: :csv

    assert_match(/Kunde,Auftrag,Status,Abschlussdatum,Geleistet,Verrechenbar,Verrechnet,Verrechnung offen/, response.body)
    assert_match(/,PITC-PT: PuzzleTime,[^,]+,31\.12\.2006,/, response.body)
  end

  test 'GET index js updates csv export link with current filters' do
    get :index, xhr: true, format: :js, params: { department_id: departments(:devone).id }

    assert_match(%r{reports/billing\.csv\?[^"']*department_id=#{departments(:devone).id}}, response.body)
  end
end
