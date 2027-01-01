
class DashboardController < ApplicationController
  def index
    if admin?
      @leads = Lead.all
    else
      @leads = @leads = Lead.all
    end

    @total_leads = @leads.count

    @pending_leads = @leads.where(
      status: [
        "New",
        "Contacted",
        "Interested",
        "Call Back",
        "Follow-up"
      ]
    ).count

    @converted_leads = @leads.where(
      status: "Converted"
    ).count

    @today_follow_ups = FollowUp
      .includes(:lead)
      .where(lead_id: @leads.select(:id))
      .where(follow_up_date: Date.current)
      .where.not(call_status: "Completed")
      .order(:follow_up_time)

    @overdue_follow_ups = FollowUp
      .includes(:lead)
      .where(lead_id: @leads.select(:id))
      .where("follow_up_date < ?", Date.current)
      .where.not(call_status: "Completed")

    @status_counts = {}

    Lead::STATUSES.each do |status|
      @status_counts[status] = @leads.where(status: status).count
    end
  end
end
