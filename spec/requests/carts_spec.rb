require 'rails_helper'

RSpec.describe "/carts", type: :request do
  describe "POST /cart" do
    context "when creating an empty cart" do
      it "creates a new cart and returns it" do
        post '/cart', as: :json
        expect(response).to have_http_status(:created)
        
        cart = JSON.parse(response.body)
        expect(cart['id']).to be_present
        expect(cart['total_price']).to eq(0.0)
        expect(cart['items']).to eq([])
      end
    end
  end

  describe "GET /cart" do
    context "when cart does not exist" do
      it "returns not found" do
        get '/cart', as: :json
        expect(response).to have_http_status(:not_found)
        
        error = JSON.parse(response.body)
        expect(error['message']).to eq('Cart not found')
      end
    end
  end

  describe "POST /add_items" do
    let!(:product) { Product.create(name: "Test Product", price: 10.0) }

    context 'when the product already is in the cart' do
      it 'updates the quantity of the existing item in the cart' do
        post '/cart', as: :json
        expect(response).to have_http_status(:created)
        cart_id = JSON.parse(response.body)['id']
        
        post '/cart/add_items', params: { cart_id: cart_id, product_id: product.id, quantity: 1 }, as: :json
        expect(response).to have_http_status(:ok)
        first_response = JSON.parse(response.body)
        expect(first_response['items'].first['quantity']).to eq(1)
        
        post '/cart/add_items', params: { cart_id: cart_id, product_id: product.id, quantity: 1 }, as: :json
        expect(response).to have_http_status(:ok)
        
        cart_response = JSON.parse(response.body)
        expect(cart_response['items'].first['quantity']).to eq(2)
      end
    end
    
    context 'when adding a new product to the cart' do
      it 'creates a new cart item with the specified quantity' do
        post '/cart', as: :json
        cart_id = JSON.parse(response.body)['id']
        
        post '/cart/add_items', params: { cart_id: cart_id, product_id: product.id, quantity: 3 }, as: :json
        expect(response).to have_http_status(:ok)
        
        cart = JSON.parse(response.body)
        expect(cart['items'].size).to eq(1)
        expect(cart['items'].first['quantity']).to eq(3)
        expect(cart['total_price']).to eq(30.0)
      end
    end
    
    context 'when adding multiple different products' do
      let!(:product2) { Product.create(name: "Another Product", price: 20.0) }
      
      it 'adds all products to the cart' do
        post '/cart', as: :json
        cart_id = JSON.parse(response.body)['id']
        
        post '/cart/add_items', params: { cart_id: cart_id, product_id: product.id, quantity: 2 }, as: :json
        post '/cart/add_items', params: { cart_id: cart_id, product_id: product2.id, quantity: 1 }, as: :json
        
        expect(response).to have_http_status(:ok)
        cart = JSON.parse(response.body)
        expect(cart['items'].size).to eq(2)
        expect(cart['total_price']).to eq(40.0)
      end
    end
    
    context 'when product does not exist' do
      it 'returns not found error' do
        post '/cart', as: :json
        cart_id = JSON.parse(response.body)['id']
        
        post '/cart/add_items', params: { cart_id: cart_id, product_id: 99999, quantity: 1 }, as: :json
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
