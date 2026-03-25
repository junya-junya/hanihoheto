class ProfilesController < AuthenticatedController
  def index
    @my_profile = current_user.profile
    @profiles = Profile.directory_for(current_user)
  end
end
