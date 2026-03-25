class ContactRequestMailer < ApplicationMailer
  def requested
    @contact_request = params[:contact_request]
    @user = @contact_request.receiver
    @from_user = @contact_request.sender
    @text = @contact_request.message

    mail to: @user.email, subject: "コンタクト申請が届きました"
  end

  def approved
    @contact_request = params[:contact_request]
    @user = @contact_request.sender
    @by_user = @contact_request.receiver
    @text = @contact_request.message

    mail to: @user.email, subject: "コンタクト申請が承認されました"
  end
end
