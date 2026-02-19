module Api
  module V1
    class ProductsController < ApplicationController
      def index
        page = params[:page].to_i
        page = 1 if page <= 0

        per_page = 6

        products = Product
                    .order(:id) #  VERY IMPORTANT
                    .offset((page - 1) * per_page)
                    .limit(per_page)

        next_page = products.size < per_page ? nil : page + 1

        render json: {
          products: products,
          nextPage: next_page
        }
      end

      def show
        render json: Product.find(params[:id])
      end

      def create
        product = Product.new(product_params)
        if product.save
          render json: product, status: :created
        else
          render json: { errors: product.errors.full_messages }, status: 422
        end
      end

      def update
        product = Product.find(params[:id])
        if product.update(product_params)
          render json: product
        else
          render json: { errors: product.errors.full_messages }, status: 422
        end
      end

      def destroy
        Product.find(params[:id]).destroy
        render json: { message: "Product deleted" }
      end

      private

      def product_params
        params.require(:product).permit(:title, :price, :stock)
      end
    end
  end
end
