class UsersController < ApplicationController
  def create
    user = User.new(user_params)
    if user.save
      render json: user, status: 200
    else
      render json: { error: user.errors.full_messages }, status: 422
    end
  end

  def top_customers
    users = User.joins(:orders)
              .select("users.id , users.name, users.email, sum(orders.amount) as total_spend")
              .group("users.id, users.name")
              .order("sum(orders.amount) desc")
              .limit(3)

    result = users.map do |user|
      {
        user_id: user.id,
        name: user.name,
        email: user.email,
        total_spend: user.total_spend.to_f
      }
    end
    render json: { data: result }, status: :ok
  end

  def top_customers_with_pagination
    page = params[:page].to_i || 1
    page = 1 if page <= 0
    per_page = params[:per_page].to_i || 1
    per_page = 3 if per_page < 3
    users = User.joins(:orders)
                .select("users.id, users.email, users.name, sum(orders.amount) as total_spend")
                .group("users.id, users.name, users.email")
                .order("sum(orders.amount) desc")
                .limit(page)
                .offset((page - 1) * per_page)
    result = users.map do |user|
      {
        user_id: user.id,
        email: user.email,
        name: user.name,
        total_spend: user.total_spend.to_f
      }
    end
    total_users = User.joins(:orders)
                  .group("users.id")
                  .count
                  .size
    render json: { data: result, page: page, total: total_users }, status: :ok
  end

  def top_customers_30_days
    users = User.joins(:orders)
            .select("users.id, users.name, users.email, sum(amount) as total_spend")
            .group("users.id, users.name")
            .order("sum(orders.amount) desc")
            .where("orders.created_at >= ?", 30.days.ago)
            .limit(3)
    result = users.map do |user|
      {
        user_id: user.id,
        name: user.name,
        email: user.email,
        total_spend: user.total_spend.to_f
      }
    end
    render json: { data: result }, status: :ok
  end

  private

  def user_params
    params.require(:user).permit(:name, :email)
  end
end
