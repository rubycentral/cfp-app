require 'rails_helper'

RSpec.describe 'Speakers', type: :request do
  let(:event) { create(:event) }
  let(:proposal) { create(:proposal_with_track, event: event) }
  let(:speaker_user) { create(:user) }
  let(:co_speaker_user) { create(:user) }
  let!(:speaker) { create(:speaker, :with_name, :with_email, proposal: proposal, event: event, user: speaker_user) }
  let!(:co_speaker) { create(:speaker, :with_name, :with_email, proposal: proposal, event: event, user: co_speaker_user) }

  describe 'DELETE /speakers/:id' do
    it 'requires sign-in' do
      expect { delete speaker_path(co_speaker) }.not_to change(Speaker, :count)
      expect(response).to redirect_to(new_session_url)
    end

    it 'does not let a user who is not on the proposal withdraw a speaker' do
      sign_in create(:user)

      expect { delete speaker_path(co_speaker) }.not_to change(Speaker, :count)
      expect(response).to redirect_to(root_path)
      expect(flash[:danger]).to eq('You are not a listed speaker for the proposal you are trying to access.')
    end

    it 'does not let event staff who are not on the proposal withdraw a speaker here' do
      sign_in create(:organizer, event: event)

      expect { delete speaker_path(co_speaker) }.not_to change(Speaker, :count)
      expect(response).to redirect_to(root_path)
    end

    it 'lets a speaker withdraw themselves' do
      sign_in speaker_user

      expect { delete speaker_path(speaker) }.to change(Speaker, :count).by(-1)
      expect(Speaker.exists?(speaker.id)).to be false
      expect(response).to redirect_to(root_path)
      expect(flash[:info]).to eq("You have withdrawn from #{proposal.title}.")
    end

    it 'lets a speaker withdraw a co-speaker' do
      sign_in speaker_user

      expect { delete speaker_path(co_speaker) }.to change(Speaker, :count).by(-1)
      expect(Speaker.exists?(co_speaker.id)).to be false
      expect(response).to redirect_to(event_proposal_path(event, proposal))
      expect(flash[:info]).to eq("#{co_speaker.email} has been withdrawn from #{proposal.title}.")
    end

    it 'refuses to withdraw the only remaining speaker' do
      co_speaker.destroy
      sign_in speaker_user

      expect { delete speaker_path(speaker) }.not_to change(Speaker, :count)
      expect(response).to redirect_to(event_proposal_path(event, proposal))
      expect(flash[:danger]).to eq('This speaker can no longer be withdrawn from the proposal.')
    end

    it 'refuses once the proposal is finalized' do
      proposal.update_columns(state: 'accepted')
      sign_in speaker_user

      expect { delete speaker_path(co_speaker) }.not_to change(Speaker, :count)
      expect(response).to redirect_to(event_proposal_path(event, proposal))
      expect(flash[:danger]).to eq('This speaker can no longer be withdrawn from the proposal.')
    end
  end
end
