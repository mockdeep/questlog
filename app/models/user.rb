# frozen_string_literal: true

class User < ApplicationRecord
  belongs_to :account, dependent: :destroy, polymorphic: true

  has_many :stats, dependent: :destroy
  has_many :tasks, dependent: :destroy
  has_many :unfinished_tasks,
           -> { where(tasks: { done_at: nil }) },
           class_name: "Task",
           inverse_of: :user
  has_many :tags, dependent: :destroy

  delegate :guest?, :email, to: :account

  has_many(:push_subscriptions, dependent: :delete_all)

  def undone_and_pending_tasks
    tasks.undone.ordered.includes(:tags) + tasks.pending.includes(:tags)
  end

  def admin?
    account.present? && !guest? && email == "lobatifricha@gmail.com"
  end

  def ordered_tags
    tags.ordered
  end

  def absorb(other)
    self.tasks += other.tasks
    User.reset_counters(id, :unfinished_tasks)
    merge_tags(other.tags)
    other.reload.destroy
  end

  def merge_tags(other_tags)
    tag_names = tags.pluck(:name)
    other_tags.each do |other_tag|
      if tag_names.include?(other_tag.name)
        tag = tags.find_by(name: other_tag.name)
        other_tag.tasks.each do |task|
          task.tags << tag
        end
        other_tag.destroy
      else
        other_tag.update!(user: self)
      end
    end
  end

  # Sends a push notification to each device the user turned notifications on
  # for and is still logged in on. `path` is the page to open when the
  # notification is clicked.
  def notify(title:, body:, path:)
    push_subscriptions.active.each do |subscription|
      PushNotificationJob.perform_later(subscription, title:, body:, path:)
    end
  end
end
