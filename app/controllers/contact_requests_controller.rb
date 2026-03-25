class ContactRequestsController < AuthenticatedController
  before_action :set_receiver_profile, only: %i[new create]
  before_action :redirect_if_requesting_own_profile!, only: %i[new create]
  before_action :set_received_contact_request, only: :approve

  def new
    @contact_request = ContactRequest.new
  end

  def create
    @contact_request = ContactRequest.submit!(
      sender: current_user,
      receiver: @receiver_profile.user,
      message: contact_request_params[:message]
    )

    redirect_to profiles_path, notice: "#{@receiver_profile.display_name}さんへコンタクト申請を送りました。"
  rescue ContactRequest::DuplicatePendingRequestError
    redirect_to profiles_path, notice: ContactRequest::DUPLICATE_PENDING_REQUEST_MESSAGE
  rescue ActiveRecord::RecordInvalid => error
    @contact_request = error.record
    render :new, status: :unprocessable_content
  end

  def received
    @items = current_user.received_contact_requests.includes(sender: :profile).order(created_at: :desc)
  end

  def approve
    @contact_request.approve!

    redirect_to received_contact_requests_path, notice: "#{@contact_request.sender.profile.display_name}さんの申請を承認しました。"
  rescue ContactRequest::AlreadyApprovedError
    redirect_to received_contact_requests_path, notice: "この申請はすでに承認済みです。"
  end

  private

  def set_receiver_profile
    @receiver_profile = Profile.find(params[:profile_id])
  end

  def redirect_if_requesting_own_profile!
    return unless @receiver_profile.user_id == current_user.id

    redirect_to profiles_path, alert: "自分自身にはコンタクト申請できません。"
  end

  def set_received_contact_request
    @contact_request = current_user.received_contact_requests.includes(sender: :profile).find(params[:id])
  end

  def contact_request_params
    params.require(:contact_request).permit(:message)
  end
end
