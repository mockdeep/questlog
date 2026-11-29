# frozen_string_literal: true

RSpec.describe BulkTasksController, "#create" do
  let(:valid_attributes) { { titles: "*1d breath\n#home @10pm go to bed" } }
  let(:valid_params) { { bulk_task: valid_attributes } }

  context "when the user does not exist" do
    it "creates a new user" do
      expect do
        post "/bulk_task", params: valid_params
      end.to change(User, :count).by(1)
    end

    it "sets the current user in the session" do
      post "/bulk_task", params: valid_params

      expect(session[:user_id]).not_to be_nil
    end

    it "creates the tasks" do
      expect do
        post "/bulk_task", params: valid_params
      end.to change(Task, :count).by(2)
    end
  end

  context "when the user exists" do
    let(:user) { create(:user) }

    before(:each) do
      login_as(user)
    end

    it "creates multiple tasks" do
      expect do
        post "/bulk_task", params: valid_params
      end.to change(Task, :count).by(2)
      expect(Task.undone.first.title).to eq "breath"
      expect(Task.done.first.title).to eq "go to bed"
    end

    it "redirects to tasks#index" do
      post "/bulk_task", params: valid_params

      expect(response).to redirect_to("/tasks")
    end
  end
end
