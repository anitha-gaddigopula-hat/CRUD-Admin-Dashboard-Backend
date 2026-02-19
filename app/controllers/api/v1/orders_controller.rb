module Api
  module V1
    class OrdersController < ApplicationController
      before_action :set_order, only: [ :show, :update, :destroy ]

      def index
        orders = Order.includes(:user, :product).order(created_at: :desc)
        render json: orders.as_json(include: [ :user, :product ])
      end

      def show
        render json: @order.as_json(include: [ :user, :product ])
      end

      def create
        user = User.find_by(id: params[:order][:user_id])
        return render json: { error: "User not found" }, status: :not_found unless user

        product = Product.find_by(id: params[:order][:product_id])
        return render json: { error: "Product not found" }, status: :not_found unless product

        if params[:order][:quantity].to_i <= 0
          return render json: { error: "Quantity must be greater than 0" }, status: :unprocessable_entity
        end

        if product.stock < params[:order][:quantity].to_i
          return render json: { error: "Insufficient stock" }, status: :unprocessable_entity
        end

        order = Order.new(order_params)

        if order.save
          # reduce stock
          product.update!(stock: product.stock - order.quantity)

          render json: order.as_json(include: [ :user, :product ]), status: :created
        else
          render json: { error: order.errors.full_messages.first }, status: :unprocessable_entity
        end
      end


      def update
        if @order.update(order_params)
          render json: @order.as_json(include: [ :user, :product ])
        else
          render json: { error: @order.errors.full_messages.first }, status: :unprocessable_entity
        end
      end

      def destroy
        @order.destroy
        render json: { message: "Order Deleted Successfully" }
      end

      private

      def set_order
        @order = Order.find_by(id: params[:id])
        render json: { error: "Order not found" }, status: :not_found unless @order
      end

      def order_params
        params.require(:order).permit(:user_id, :product_id, :quantity, :status)
      end
    end
  end
end
