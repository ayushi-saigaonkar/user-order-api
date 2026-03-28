class OrdersController < ApplicationController
  def create
    user = User.find_by(id: params[:order][:user_id])
    return render json: { error: "User not found" }, status: 404 unless user
    order = user.orders.new(order_params)
    if order.save
      render json: order, status: 200
    else
      render json: { error: order.errors.full_messages }, status: 422
    end
  end

  private

  def order_params
    params.require(:order).permit(:user_id, :amount)
  end
end
