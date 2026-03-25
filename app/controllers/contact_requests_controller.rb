class ContactRequestsController < AuthenticatedController
  def new
    @profile = Profile.find(params[:profile_id])
    if @profile.user_id == current_user.id
      redirect_to profiles_path, alert: "自分自身にはコンタクト申請できません。"
      return
    end

    @contact_request = ContactRequest.new
  end

  def create
    @profile = Profile.find(params[:profile_id])
    if @profile.user_id == current_user.id
      redirect_to profiles_path, alert: "自分自身にはコンタクト申請できません。"
      return
    end

    @contact_request = ContactRequest.new(
      sender_id: current_user.id,
      receiver_id: @profile.user_id,
      message: params.dig(:contact_request, :message),
      status: "pending"
    )

    begin
      if params.dig(:contact_request, :message).to_s.strip == ""
        flash.now[:alert] = "メッセージを入力してください。"
        render :new, status: :unprocessable_content
        return
      end

      old_one = ContactRequest.where(sender_id: current_user.id, receiver_id: @profile.user_id, status: "pending").first
      if old_one
        redirect_to profiles_path, notice: "すでにコンタクト申請を送っています。"
        return
      end

      ContactRequestMailer.requested(@profile.user, current_user, params.dig(:contact_request, :message)).deliver_now
      @contact_request.save!
      p = @profile
      p.received_contact_requests_count = p.received_contact_requests_count.to_i + 1
      p.save!

      redirect_to profiles_path, notice: "#{@profile.display_name}さんへコンタクト申請を送りました。"
    rescue StandardError
      redirect_to profiles_path, alert: "コンタクト申請に失敗しました。"
    end
  end

  def received
    @items = current_user.received_contact_requests.includes(sender: :profile).order(created_at: :desc)
  end

  def approve
    begin
      x = current_user.received_contact_requests.find(params[:id])
      if x.sender_id == current_user.id
        redirect_to received_contact_requests_path, alert: "自分自身の申請は承認できません。"
        return
      end

      if x.status == "approved"
        redirect_to received_contact_requests_path, notice: "この申請はすでに承認済みです。"
        return
      end

      ContactRequestMailer.approved(x.sender, current_user, x.message).deliver_now
      x.status = "approved"
      x.save!
      p = current_user.profile
      p.approved_contact_requests_count = p.approved_contact_requests_count.to_i + 1
      p.save!

      redirect_to received_contact_requests_path, notice: "#{x.sender.profile.display_name}さんの申請を承認しました。"
    rescue StandardError
      redirect_to received_contact_requests_path, alert: "承認に失敗しました。"
    end
  end
end
