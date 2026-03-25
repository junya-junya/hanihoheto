class MyProfilesController < AuthenticatedController
  def edit
    @profile = current_user.profile
  end

  def update
    @profile = current_user.profile

    if @profile.update(profile_params)
      redirect_to profiles_path, notice: "プロフィールを更新しました。"
    else
      flash.now[:alert] = "入力内容を確認してください。"
      render :edit, status: :unprocessable_content
    end
  end

  private

  def profile_params
    params.require(:profile).permit(:display_name, :occupation, :location, :website, :bio)
  end
end
