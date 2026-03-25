class ContactRequestMailer < ApplicationMailer
  def requested(user, from_user, text)
    @user = user
    @from_user = from_user
    @text = text

    mail to: @user.email, subject: "コンタクト申請が届きました"
  end

  def approved(user, by_user, text)
    @user = user
    @by_user = by_user
    @text = text

    mail to: @user.email, subject: "コンタクト申請が承認されました"
  end
end
