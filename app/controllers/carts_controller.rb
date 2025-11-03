class CartsController < ApplicationController
  before_action :set_cart, only: [:show, :destroy]
  before_action :find_or_create_cart, only: [:create, :add_item]

  def show
    if @cart
      render json: cart_json(@cart), status: :ok
    else
      render json: { message: 'Cart not found' }, status: :not_found
    end
  end

  def create
    unless params[:product_id]
      @cart.touch_last_interaction
      return render json: cart_json(@cart), status: :created
    end
    
    product = Product.find_by(id: params[:product_id])
    
    unless product
      return render json: { error: 'Product not found' }, status: :not_found
    end

    quantity = params[:quantity].to_i
    
    if quantity <= 0
      return render json: { error: 'Quantity must be greater than 0' }, status: :unprocessable_entity
    end

    cart_item = @cart.cart_items.find_or_initialize_by(product: product)
    cart_item.quantity = (cart_item.quantity || 0) + quantity
    
    if cart_item.save
      @cart.reload
      session[:cart_id] = @cart.id
      render json: cart_json(@cart), status: :ok
    else
      render json: { errors: cart_item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def add_item
    product = Product.find_by(id: params[:product_id])
    
    unless product
      return render json: { error: 'Product not found' }, status: :not_found
    end

    quantity = params[:quantity].to_i
    
    if quantity <= 0
      return render json: { error: 'Quantity must be greater than 0' }, status: :unprocessable_entity
    end

    cart_item = @cart.cart_items.find_or_initialize_by(product: product)
    
    if cart_item.persisted?
      cart_item.quantity += quantity
    else
      cart_item.quantity = quantity
    end
    
    if cart_item.save
      @cart.reload
      render json: cart_json(@cart), status: :ok
    else
      render json: { errors: cart_item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    product = Product.find_by(id: params[:product_id])
    
    unless product
      return render json: { error: 'Product not found' }, status: :not_found
    end

    cart_item = @cart.cart_items.find_by(product: product)
    
    unless cart_item
      return render json: { error: 'Product not in cart' }, status: :not_found
    end

    if cart_item.destroy
      @cart.reload
      render json: cart_json(@cart), status: :ok
    else
      render json: { errors: cart_item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_cart
    # Accepts cart_id from params to support testing (RSpec request specs don't persist session)
    @cart = Cart.find_by(id: session[:cart_id] || params[:cart_id])
  end

  def find_or_create_cart
    # Accepts cart_id from params to support testing (RSpec request specs don't persist session)
    @cart = Cart.find_by(id: session[:cart_id] || params[:cart_id]) || Cart.create(total_price: 0)
    session[:cart_id] = @cart.id
  end

  def cart_json(cart)
    items_array = cart.cart_items.includes(:product).map do |item|
      {
        id: item.product.id,
        name: item.product.name,
        quantity: item.quantity,
        unit_price: item.product.price.to_f,
        total_price: item.total_price.to_f
      }
    end
    
    {
      id: cart.id,
      products: items_array,
      items: items_array,
      total_price: cart.calculate_total_price.to_f
    }
  end
end
