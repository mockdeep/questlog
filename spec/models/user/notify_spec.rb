# frozen_string_literal: true

RSpec.describe User, "#notify" do
  def message = { title: "Hi", body: "Hello", path: "/account" }

  it "queues a notification for each of the user's subscriptions" do
    user = create(:user)
    create_list(:push_subscription, 2, user:)

    expect { user.notify(**message) }
      .to have_enqueued_job(PushNotificationJob).exactly(2).times
  end

  it "passes the subscription and message to the job" do
    subscription = create(:push_subscription)

    expect { subscription.user.notify(**message) }
      .to have_enqueued_job(PushNotificationJob).with(subscription, **message)
  end

  it "skips other users' subscriptions" do
    create(:push_subscription)

    expect { create(:user).notify(**message) }.not_to have_enqueued_job
  end
end
