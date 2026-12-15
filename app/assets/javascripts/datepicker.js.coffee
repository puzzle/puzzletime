#  Copyright (c) 2006-2017, Puzzle ITC GmbH. This file is part of
#  PuzzleTime and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/puzzle/puzzletime.


app = window.App ||= {}

# Initializes date pickers on inputs with class .date,
# works as week picker if data-format="week"
app.datepicker = new class
  i18n = ->
    $.datepicker.regional[$('html').attr('lang')]

  formatWeek = (date) ->
    week = $.datepicker.iso8601Week(date)
    if date.getMonth() + 1 == 12 && Number(week) == 1
      "#{date.getFullYear() + 1} #{week}"
    else
      "#{date.getFullYear()} #{week}"

  onSelect = (dateString, instance) =>
    if instance.input.data('format') == 'week'
      date = $.datepicker.parseDate(i18n().dateFormat, dateString)
      instance.input.val(formatWeek(date))
    instance.input.trigger('change')

  options = $.extend({ onSelect, showWeek: true }, i18n())

  unavailableDates = ($input) ->
    (date) ->
      if $input.hasClass('only-mondays')
        return [date.getDay() == 1, '', 'Bitte wähle einen Montag aus']
      if $input.hasClass('only-fridays')
        return [date.getDay() == 5, '', 'Bitte wähle einen Freitag aus']
      [true, '', '']  # allow all dates by default


  # jQuery UI's 'yy' needs four digits, so on Enter it would pick the highlighted day
  # instead; expand d.m.yy with the same century cutoff as the backend (%y: 00-68 => 20xx)
  expandShortYear = (event) ->
    $input = $(event.target)
    value = $.trim($input.val())
    return unless /^\d{1,2}\.\d{1,2}\.\d{2}$/.test(value)
    try
      date = $.datepicker.parseDate('dd.mm.y', value, { shortYearCutoff: 68 })
      $input.datepicker('setDate', date)
    catch
      # invalid day or month: leave the input to server validation

  init: ->
    $('input.date').each((_i, elem) ->
      # bound before .datepicker() so it runs ahead of its Enter handling
      $(elem).off('.shortYear')
        .on('keydown.shortYear', (event) -> expandShortYear(event) if event.key == 'Enter')
        .on('change.shortYear', expandShortYear)
      $(elem).datepicker($.extend({}, options, {
        changeYear: $(elem).data('changeyear')
        changeMonth: $(elem).data('changemonth')
        beforeShowDay: unavailableDates($(elem))
        dateFormat: 'dd.mm.yy'
        setDate: $(elem).val()
      })))
    @bindListeners()

  formatWeek: formatWeek

  bindListeners: (unbind) ->
    func = if unbind then 'off' else 'on'

    $(document)[func]('click', 'input.date + .input-group-addon', @show)

  show: (event) ->
    field = $(event.target)
    if !field.is('input.date')
      field = field.closest('.input-group').find('.date')
    field.datepicker('show')


document.addEventListener "turbolinks:before-cache", ->
  $.datepicker.dpDiv.remove()

  for element in document.querySelectorAll("input.hasDatepicker")
    $(element).datepicker("destroy")

document.addEventListener "turbolinks:before-render", (event) ->
  $.datepicker.dpDiv.appendTo(event.data.newBody)

$(document).on('turbolinks:load', ->
  app.datepicker.init()
)
