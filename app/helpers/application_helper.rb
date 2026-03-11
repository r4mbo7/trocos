module ApplicationHelper
  def format_hours(decimal_hours)
    total_minutes = (decimal_hours * 60).round
    hours = total_minutes / 60
    minutes = total_minutes % 60
    minutes.zero? ? "#{hours}h" : "#{hours}h #{minutes}min"
  end
end
