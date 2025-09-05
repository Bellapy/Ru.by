require 'sinatra'
require 'sinatra/reloader'
require 'httparty'

set :public_folder, File.dirname(__FILE__) + '/public'
API_URL = "https://apifakedelivery.vercel.app"

helpers do
  def format_price(price)
    "%.2f" % price
  end
end

get '/' do
  erb :splash, layout: false
end

get '/login' do
  erb :login, layout: false
end

post '/login' do
  email = params['email']
  password = params['senha']
  users = HTTParty.get("#{API_URL}/users").parsed_response
  user_found = users.find { |user| user['email'] == email && user['senha'] == password }
  if user_found
    redirect '/home'
  else
    redirect '/login?error=true'
  end
end

get '/home' do
  @restaurants = HTTParty.get("#{API_URL}/restaurants").parsed_response
  foods = HTTParty.get("#{API_URL}/foods").parsed_response

  desired_popular_names = ["Marmita", "Pizza de Calabresa", "Combo Whopper"]
  
  popular_foods = desired_popular_names.map do |name|
    foods.find { |food| food['name'] == name }
  end.compact

  @popular_items = popular_foods.map do |food|
    restaurant_data = @restaurants.find { |r| r['id'] == food['restaurantId'] }
    { food: food, restaurant: restaurant_data }
  end
  
  erb :home
end

get '/restaurants/:id' do
  restaurant_id = params['id']
  @restaurant = HTTParty.get("#{API_URL}/restaurants/#{restaurant_id}").parsed_response
  all_foods = HTTParty.get("#{API_URL}/foods").parsed_response
  @foods_from_restaurant = all_foods.select { |food| food['restaurantId'] == restaurant_id }
  erb :restaurant_details
end

get '/foods/:id' do
  food_id = params['id']
  @food = HTTParty.get("#{API_URL}/foods/#{food_id}").parsed_response
  erb :food_details
end

# --- NOVA ROTA PARA A SACOLA ---
get '/cart' do
  
  @sample_item = HTTParty.get("#{API_URL}/foods/6").parsed_response 


  @cart_items = [
    { item: @sample_item, quantity: 1 }
  ]

  
  @subtotal = @cart_items.sum { |line| line[:item]['price'] * line[:quantity] }
  @delivery_fee = 7.00 # Valor fixo da imagem de referência
  @total = @subtotal + @delivery_fee

  erb :cart, layout: false
end