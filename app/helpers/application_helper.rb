module ApplicationHelper
  def flash_class(type)
    {
      "alert" => "flash flash--alert",
      "notice" => "flash flash--notice"
    }.fetch(type.to_s, "flash")
  end

  def profile_website_link(profile)
    return if profile.website.blank?

    link_to profile.website, profile.website_url, target: "_blank", rel: "noreferrer"
  end
end
