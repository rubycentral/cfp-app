class SpeakersController < ApplicationController
  before_action :require_user
  before_action :require_speaker
  before_action :require_withdrawable

  def destroy
    proposal = @speaker.proposal
    @speaker.destroy

    if current_user.id == @speaker.user_id
      redirect_to root_path, status: :see_other, flash: {info: "You have withdrawn from #{proposal.title}."}
    else
      redirect_to [proposal.event, proposal], status: :see_other, flash: {info: "#{@speaker.email} has been withdrawn from #{proposal.title}."}
    end
  end

  private

  # Only the proposal's own speakers may withdraw one of them
  def require_speaker
    @speaker = Speaker.find_by!(id: params[:id])

    unless @speaker.proposal&.has_speaker?(current_user)
      redirect_to root_path, flash: {danger: 'You are not a listed speaker for the proposal you are trying to access.'}
    end
  end

  # Same conditions under which proposals/show renders the Withdraw button
  def require_withdrawable
    proposal = @speaker.proposal

    if proposal.speakers.size <= 1 || proposal.finalized?
      redirect_to [proposal.event, proposal], flash: {danger: 'This speaker can no longer be withdrawn from the proposal.'}
    end
  end
end
