require "gosu"

require_relative "parseFile"
require_relative "handleBoard"
require_relative "neuron"
require_relative "response"
require_relative "neuralNetwork"

module NeuronType
    INPUT_NEURON    = 0
    REGULAR_NEURON  = 1
    OUTPUT_NEURON   = 2
end

module AF
    def AF.sigmoid(x)
        1.0 / (1.0 + Math.exp(-x))
    end

    def AF.sigmoid_prime(x)
        sigmoid(x) * (1 - sigmoid(x))
    end

    def AF.tanh(x)
        Math.tanh(x)
    end

    def AF.relu(x)
        x > 0 ? x : 0
    end

    def AF.leaky_relu(x)
        x > 0 ? x : 0.01 * x
    end

    def AF.elu(x)
        x > 0 ? x : Math.exp(x) - 1
    end
end

class Link
    attr_reader :weight
    attr_accessor :parent, :child, :value_modified

    def initialize(parent, child)
        @parent = parent
        @child = child
        @weight = rand(-50..50) / 10.0

        @value_modified = false # Only used for visualisation
    end

    def weight=(new_weight)
        @value_modified = true if @weight != new_weight
        @weight = new_weight
    end
end

# train(layers)

$equal_value_warning = false
$sleep = 0.1
$precision = 13 # if nil, no rounding is performed
$last_layer_id = 0
$epoch = 1
$mouse_pos = [0, 0]
$mouse_pressed = false

# Visualisation
class NeuronRectangle
    TEXT_Z = 1000

    attr_accessor :x, :y, :width, :height, :color

    def initialize(x, y, width, height, color, neuron)
        @x = x
        @y = y
        @width = width
        @height = height
        @color = color
        @neuron = neuron
        @hover = false
        @@selected = false
        @selected_pos = nil
        @@font ||= Gosu::Font.new(12)
        
        @connections = []
    end

    def draw
        color = @color
        color = Gosu::Color::YELLOW if @neuron.value_modified
        @hover = false if not $mouse_pressed and @hover
        if $mouse_pos[0] >= @x and $mouse_pos[0] <= @x + @width and $mouse_pos[1] >= @y and $mouse_pos[1] <= @y + @height and not @@selected
            color = Gosu::Color::GREEN
            @hover = true

            if $mouse_pressed
                if not @selected_pos
                    @selected_pos = $mouse_pos
                    @@selected = true
                end
            end
        end

        if @selected_pos
            @x += $mouse_pos[0] - @selected_pos[0]
            @y += $mouse_pos[1] - @selected_pos[1]
            @selected_pos = $mouse_pos
            color = Gosu::Color::GREEN

            if not $mouse_pressed
                @selected_pos = nil
                @@selected = false
            end
        end
        Gosu::draw_rect(@x, @y, @width, @height, color, 0)
        @@font.draw_text("#{@neuron.id}", @x + 5, @y + @height / 20, TEXT_Z, 1, 1, Gosu::Color::BLACK)
        @@font.draw_text("Value: #{(@neuron.value ? ($precision ? @neuron.value.round($precision) : @neuron.value) : "NIL")}", @x + 5, @y + @height / 4, TEXT_Z, 1, 1, Gosu::Color::BLACK)
        @@font.draw_text("Bias: #{$precision ? @neuron.bias : @neuron.bias}", @x + 5, @y + @height / 4 + 15, TEXT_Z, 1, 1, Gosu::Color::BLACK)
        @@font.draw_text("Response: #{@neuron.response}", @x + 5, @y + @height / 4 + 30, TEXT_Z, 1, 1, Gosu::Color.new(255, 0, 170)) if @neuron.response != nil
    end
    
    def draw_connections
        @connections.each_with_index do |rect, i|
            next if not rect

            intensity = (128 + 128 * (@neuron.links[i].weight / 5.0)).round.clamp(0, 255) rescue 0

            color = Gosu::Color.new(255, intensity, 0, 0)
            color = Gosu::Color::YELLOW if @neuron.links[i].value_modified
            color = Gosu::Color::GREEN if @hover
            Gosu::draw_line(@x + @width, @y + @height / 2, color, rect.x, rect.y + rect.height / 2, color, TEXT_Z/2)

            if @hover
                dx_mid = (@x + @width + rect.x) / 2
                dy_mid = (@y + @height / 2 + rect.y + rect.height / 2) / 2

                Gosu::draw_rect(dx_mid - 5, dy_mid - 5, 30, 20, Gosu::Color::WHITE, TEXT_Z)
                @@font.draw_text("#{(@neuron.links[i].weight ? ($precision ? @neuron.links[i].weight.round($precision) : @neuron.links[i].weight) : "NIL")}", dx_mid, dy_mid, TEXT_Z, 1, 1, Gosu::Color::BLACK)
            end
        end
    end

    def connect_to(rect)
        @connections << rect
    end
end

class Visualization < Gosu::Window

    RECT_WIDTH = 100
    RECT_HEIGHT = 30
    
    TOP_OFFSET = 150

    UI_Z = 10_000

    def read_board(board_set)
        @responses = []
        boards_list = list_board(board_set)
        for board in boards_list
            @responses << Response.new(board[1].to_int_array, board[0])
        end
        @responses.shuffle! # Shuffle the dataset to avoid overfitting

        # truncate some data just for testing
        @reduced_responses = @responses

        puts "Training on #{@responses.size} boards..."
    end

    def initialize(board_set)
        super 1600, 900
        self.caption = "help neural network is hard"

        @wallpaper = Gosu::Image.new("visualizer_wallpaper.jpg")

        @rectangles_layers = []
        @press_time = 0

        read_board(board_set)

        output_layer_size = 2 # 2 outputs: true or false
        hidden_layer_size = (2/3.0 * 64 + output_layer_size).to_i
        hidden_layer_count = 1
        @neuralNetwork = NeuralNetwork.new(@reduced_responses, {hidden_layer_count: hidden_layer_count, hidden_layer_size: hidden_layer_size})

        @layers = @neuralNetwork.layers

        prepare_rectangles()

        @thread = Thread.new do
            @neuralNetwork.train

            # Checking precision
            precision = 0
            unit = 1.0 / @responses.size
            for i in 0...@responses.size
                precision += ((@neuralNetwork.compute(@responses[i].input) == @responses[i].output) ? unit : 0)
            end
            puts "Precision: #{(precision*100.0).round(2)}%"
        end

        @@font ||= Gosu::Font.new(20)
    end

    def prepare_rectangles
        x = 50
        offset_multiplier = [2.0, 1.5]
        @layers.each do |layer|
            height = (layer.size * RECT_HEIGHT + (layer.size - 1) * RECT_HEIGHT)
            y = TOP_OFFSET + (self.height - height.to_f) / 2
            @rectangles_layers << []
            layer.each do |neuron|
                @rectangles_layers[-1] << NeuronRectangle.new(x, y, RECT_WIDTH, RECT_HEIGHT, Gosu::Color::WHITE, neuron)
                y += RECT_HEIGHT * offset_multiplier[1]

                @rectangles_layers[-2].each do |prev_rect|
                    prev_rect.connect_to(@rectangles_layers[-1][-1])
                end if @rectangles_layers.size > 1
            end
            x += RECT_WIDTH * offset_multiplier[0]
        end
    end

    def update
        $mouse_pos = [mouse_x, mouse_y]
        $mouse_pressed = Gosu::button_down?(Gosu::MS_LEFT)

        if Gosu::button_down?(Gosu::KB_NUMPAD_PLUS)
            @press_time += 1
            $sleep += 0.005 if @press_time > 30
        elsif Gosu::button_down?(Gosu::KB_NUMPAD_MINUS) and $sleep > 0.000
            @press_time += 1
            $sleep -= 0.005 if @press_time > 30
        else
            @press_time = 0
        end
    end

    def draw
        @wallpaper.draw(0, 0, 0, self.width.to_f / @wallpaper.width, self.height.to_f / @wallpaper.height)

        @rectangles_layers.each do |layer|
            layer.each do |rect|
                rect.draw
                rect.draw_connections
            end
        end

        Gosu::draw_rect(0, 0, self.width, TOP_OFFSET, Gosu::Color.new(128, 0, 0, 0), UI_Z)
        @@font.draw_text("Sleep: #{$sleep.round(3)}s " + (($sleep.round(3) == 0) ? "(MAXIMUM PC SPEED)" : ""), 10, 10, UI_Z, 1, 1, Gosu::Color::WHITE)
        @@font.draw_text("Drawn precision (value, weight): #{($precision ? $precision : "(NO ROUNDING PERFORMED)")}", 10, 30, UI_Z, 1, 1, Gosu::Color::WHITE)
        @@font.draw_text("Last layer id: #{$last_layer_id}", 10, 70, UI_Z, 1, 1, Gosu::Color::WHITE)
        @@font.draw_text("Epoch: #{$epoch}", 10, 90, UI_Z, 1, 1, Gosu::Color::WHITE)
        @@font.draw_text("Input: [...] | Expected ouptut: #{@neuralNetwork.computed_response.output} (#{@neuralNetwork.current_input}/#{@neuralNetwork.dataset_size})", 10, 110, UI_Z, 1, 1, Gosu::Color::WHITE) if @neuralNetwork
        if $equal_value_warning
            @@font.draw_text("WARNING: Some values in the last layers are identical!", 10, 50, UI_Z, 1, 1, Gosu::Color::RED)
        end
    end

    def button_down(id)
        super(id)
        case id
        when Gosu::KB_ESCAPE
            close
        when Gosu::KB_UP, Gosu::KB_NUMPAD_PLUS
            $sleep += 0.005
        when Gosu::KB_DOWN, Gosu::KB_NUMPAD_MINUS
            $sleep -= 0.005 if $sleep > 0.000
        end
    end

end

# Visualization.new.show

# exit(0)

def save_neural_network(neural_network, output_name)
    Marshal.dump(neural_network, File.open(output_name, "wb"))
end

def load_neural_network(input_name)
    Marshal.load(File.open(input_name, "rb"))
end

def test_network(load_network=false)
    $sleep = 0

    # Reading the dataset
    puts "Reading the dataset..."
    responses = []
    boards_list = list_board('./my_dataset.txt')
    for board in boards_list
        responses << Response.new(board[1].to_int_array, board[0])
    end
    responses.shuffle! # Shuffle the dataset to avoid overfitting

    # truncate some data just for testing
    reduced_responses = responses[0..100]

    puts "Training on #{responses.size} boards..."

    # Setting up the neural network parameters
    board_size = 64
    output_layer_size = 2 # 2 outputs: true or false
    hidden_layer_size = 5
    hidden_layer_count = 2

    # Creating the neural network
    if not load_network
        neural_network = NeuralNetwork.new(reduced_responses, {hidden_layer_count: hidden_layer_count, hidden_layer_size: hidden_layer_size})
        # Training
        neural_network.train
    else
        puts "Loading an already trained neural network..."
        neural_network = load_neural_network("neural_network.dat")
    end


    # Saving the neural network
    if not load_network
        puts "Saving the neural network..."
        save_neural_network(neural_network, "neural_network.dat")
    end

    # Checking precision
    puts "Checking precision..."
    checking_responses = responses
    precision = 0
    unit = 1.0 / checking_responses.size
    for i in 0...checking_responses.size
        precision += ((neural_network.compute(checking_responses[i].input) == checking_responses[i].output) ? unit : 0)
        print "\rPrecision on #{i + 1} responses: #{(precision*100.0).round(2)}%      "
    end
    puts
end

# test_network(true)
