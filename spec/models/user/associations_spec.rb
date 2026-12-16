# frozen_string_literal: true

RSpec.describe User, "associations" do
  it { is_expected.to belong_to(:account).dependent(:destroy) }

  it { is_expected.to have_many(:stats).dependent(:destroy) }
  it { is_expected.to have_many(:tasks).dependent(:destroy) }
  it { is_expected.to have_many(:tags).dependent(:destroy) }
  it { is_expected.to have_many(:push_subscriptions).dependent(:delete_all) }
end
