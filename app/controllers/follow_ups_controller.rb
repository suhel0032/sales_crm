class FollowUpsController < ApplicationController
  before_action :set_lead, only: [:new, :create]
  before_action :set_follow_up, only: [:update, :destroy]
  def index
    if admin?
      @follow_ups = FollowUp
        .includes(:lead)
        .order(follow_up_date: :asc)
    else
      @follow_ups = current_user.leads
        .includes(:follow_ups)
        .flat_map(&:follow_ups)
        .sort_by(&:follow_up_date)
    end

    @today_follow_ups = @follow_ups.select do |follow_up|
      follow_up.follow_up_date == Date.current
    end

    @upcoming_follow_ups = @follow_ups.select do |follow_up|
      follow_up.follow_up_date.present? &&
        follow_up.follow_up_date > Date.current
    end

    @missed_follow_ups = @follow_ups.select do |follow_up|
      follow_up.follow_up_date.present? &&
        follow_up.follow_up_date < Date.current &&
        follow_up.call_status != "Completed"
    end
  end

  def callbacks
    if admin?
      @callbacks = FollowUp.includes(:lead)
                           .where.not(call_status: "Completed")
                           .order(follow_up_date: :asc, follow_up_time: :asc)
    else
      @callbacks = current_user.leads
                               .includes(:follow_ups)
                               .flat_map(&:follow_ups)
                               .reject { |follow_up| follow_up.call_status == "Completed" }
                               .sort_by do |follow_up|
                                 [
                                   follow_up.follow_up_date || Date.current,
                                   follow_up.follow_up_time || Time.zone.now
                                 ]
                               end
    end

    today = Date.current

    @overdue_callbacks = @callbacks.select do |follow_up|
      follow_up.follow_up_date.present? &&
        follow_up.follow_up_date < today
    end

    @upcoming_callbacks = @callbacks.select do |follow_up|
      follow_up.follow_up_date == today
    end
  end


  def new
    @follow_up = @lead.follow_ups.new
  end

  def create
    @follow_up = @lead.follow_ups.new(follow_up_params)

    if @follow_up.save
      redirect_to lead_path(@lead),
                  notice: "Follow-up added successfully."
    else
      redirect_to lead_path(@lead),
                  alert: @follow_up.errors.full_messages.to_sentence
    end
  end

  def update
    if @follow_up.update(follow_up_params)
      redirect_to follow_ups_path,
                  notice: "Follow-up updated."
    else
      redirect_to follow_ups_path,
                  alert: @follow_up.errors.full_messages.to_sentence
    end
  end

  def destroy
    @follow_up.destroy
    redirect_to follow_ups_path, notice: "Follow-up deleted."
  end

  def complete
      @follow_up = FollowUp.find(params[:id])

      @follow_up.update!(
        call_status: "Completed"
      )

      redirect_to dashboard_path,
                  notice: "Follow-up marked as completed."
    end

    def missed
      @follow_up = FollowUp.find(params[:id])

      @follow_up.update!(
        call_status: "Missed"
      )

      redirect_to dashboard_path,
                  notice: "Follow-up marked as missed."
    end

  private

  def set_lead
    @lead = Lead.find(params[:lead_id])
  end

  def set_follow_up
    @follow_up = FollowUp.find(params[:id])
  end

  def follow_up_params
    params.require(:follow_up).permit(
      :follow_up_date,
      :follow_up_time,
      :call_status,
      :remarks,
      :next_follow_up_date
    )
  end
end

 

