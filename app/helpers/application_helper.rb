module ApplicationHelper
  def status_badge(status)
    colors = {
      "pending" => "bg-yellow-100 text-yellow-800 border-yellow-200",
      "approved" => "bg-green-100 text-green-800 border-green-200",
      "denied" => "bg-red-100 text-red-800 border-red-200"
    }

    content_tag(:span, status.titleize,
      class: "px-3 py-1 text-xs font-semibold rounded-full border #{colors[status]}")
  end

  def role_badge(role)
    colors = {
      "admin" => "bg-purple-100 text-purple-800 border-purple-200",
      "school_admin" => "bg-blue-100 text-blue-800 border-blue-200",
      "student" => "bg-gray-100 text-gray-800 border-gray-200"
    }

    label = role.to_s.gsub("_", " ").titleize

    content_tag(:span, label,
      class: "px-3 py-1 text-xs font-semibold rounded-full border #{colors[role.to_s]}")
  end

  def flash_class(level)
    case level.to_sym
    when :notice
      "bg-blue-100 border-blue-400 text-blue-700"
    when :success
      "bg-green-100 border-green-400 text-green-700"
    when :error, :alert
      "bg-red-100 border-red-400 text-red-700"
    when :warning
      "bg-yellow-100 border-yellow-400 text-yellow-700"
    else
      "bg-gray-100 border-gray-400 text-gray-700"
    end
  end

  def nav_link_class(path)
    current_page?(path) ?
      "text-indigo-600 font-semibold" :
      "text-gray-700 hover:text-indigo-600"
  end
end
