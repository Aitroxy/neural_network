class NeuralNetwork

    attr_accessor :layers
    attr_reader :input_size, :layer_count, :hidden_layer_count, :hidden_layer_size, :output_layer_size

    # dataset is an array of Response
    def initialize(dataset, layer_params = {hidden_layer_count: 1, hidden_layer_size: 3})
        @dataset = dataset
        @current_response = 0
    
        @layer_count = layer_params[:hidden_layer_count] + 2
        @hidden_layer_size = layer_params[:hidden_layer_size]

        answers = dataset.map { |response| response.output }.uniq
        @output_layer_size = answers.size

        @alpha = $alpha
    
        @layers = []
        for li in 0...@layer_count
            puts "Layers #{li} connections:"
            @layers << []
            if li == 0 # Input layer
                for i in 0...@dataset[0].input.size
                    @layers[-1] << Neuron.new(@dataset[0].input[i], NeuronType::INPUT_NEURON)
                end
                # set_input_data(@dataset[0].input) # Should be used later on for training
            elsif li < layer_count - 1 # Regular layer
                for i in 0...@hidden_layer_size
                    @layers[-1] << Neuron.new(nil, NeuronType::REGULAR_NEURON)
                    for prev_n in @layers[-2]
                        prev_n.connect_to(@layers[-1][-1])
                    end
                end
            else # Output layer
                for i in 0...@output_layer_size
                    @layers[-1] << Neuron.new(nil, NeuronType::OUTPUT_NEURON)
                    @layers[-1][-1].response = answers[i]
                    for prev_n in @layers[-2]
                        prev_n.connect_to(@layers[-1][-1])
                    end
                end
            end
        end

        # Visualisation
        for l in 0...@layers.size
            print "layer #{l}: ["
            for n in @layers[l]
                print "#{n.id}" + ((n == @layers[l][-1]) ? "" : ", ")
            end
            puts "]"
        end
    end

    def set_input_data(input_data)
        # Set the input data
        for i in 0...input_data.size
            @layers[0][i].value = input_data[i]
        end
    end

    def compute_layers
        # Time for actual computing
        # puts "Computing each layers:"

        for neuron in @layers[0]
            for link in neuron.links
                link.value_modified = false
            end
        end

        for i in 1...@layers.size
            # puts "== Computing layer #{i}... =="
            for j in 0...@layers[i].size
                neuron = @layers[i][j]
                neuron.value_modified = false
                
                for l in neuron.links
                    l.value_modified = false
                end

                # puts "Neuron id: #{neuron.id}"
                neuron.compute()

            end
        end
    end

    def change_weight(aimed_values)
        # Compute the gradient for each neuron
        neurons = @layers[-1]

        for i in 0...neurons.size
            neuron = neurons[i]
            av = aimed_values[i]
            neuron.gradient = (neuron.value - av) * AF::sigmoid_prime(neuron.value)
            # puts "Neuron #{neuron.id} has value #{neuron.value}"
        end

        hidden_layers = @layers[0...-1]
        for layer in hidden_layers
            for neuron in layer
                gradient_sum = 0
                for link in neuron.links
                    gradient_sum += link.child.gradient * link.weight
                end
                neuron.gradient = AF::sigmoid_prime(neuron.value) * gradient_sum
                # puts "neuron #{neuron.id} is in a hidden layer and has gradient #{neuron.gradient}"
            end
        end

        # Change the weights
        for layer in @layers
            for neuron in layer
                for link in neuron.links
                    link.weight -= @alpha * neuron.gradient * link.parent.value
                    link.weight = rand(-0.1..0.1) if link.weight.nan?
                end
                neuron.bias -= @alpha * neuron.gradient
                neuron.bias = rand(-0.1..0.1) if neuron.bias.nan?
            end
        end
    end

    def train
        # We arbitrarily define this :
        # max(neuron0, neuron1) == the right answer
        # neuron0 = when inputed "111" = "yeah boi"
        # neuron1 = when inputed "000" = "oh no cringe"

        @current_input = 0
        @current_response = @layers[-1].find_index { |neuron| neuron.response == @dataset[@current_input].output }

        result_good = false
        epoch = 1
        increment = true

        while not result_good
            # Debug
            puts "Reached input #{@current_input}" if @current_input != 0 and @current_input % 1000 == 0

            # Tells in which "epoch" we are
            # puts "@ EPOCH #{epoch}"
            sleep($sleep) if $sleep > 0

            # Compute the layers
            # puts "Computing layers..."
            compute_layers()

            # Check if the value match
            $equal_value_warning = false
            $last_layer_id = 0

            max = -1
            for i in 0...@layers[-1].size
                if max == -1 or @layers[-1][i].value > @layers[-1][max].value
                    max = i
                end
            end

            if @current_response != max
                # STDERR.puts "Invalid result, training again"
                # puts "Max is #{max} and current response is #{@current_response}"
                aimed_values = [0] * @layers[-1].size
                aimed_values[@current_response] = 1.0 # 1.0 should be enough, but we wanna attract the weights even more
                change_weight(aimed_values)
            else
                if @current_input == @dataset.size - 1
                    result_good = true
                else
                    @current_input += 1
                    @current_response = @layers[-1].find_index { |neuron| neuron.response == @dataset[@current_input].output }
                    set_input_data(@dataset[@current_input].input)
                end
            end

            # Increment epoch
            epoch += 1
            $epoch = epoch
        end

        # We have a good result
        # Setting value_modified to false for all neurons
        for layer in @layers
            for neuron in layer
                neuron.value_modified = false
                for link in neuron.links
                    link.value_modified = false
                end
            end
        end

        puts "Training done!"
    end

    def compute(input_data)
        set_input_data(input_data)
        compute_layers()
        
        max = -1
        for i in 0...@layers[-1].size
            if max == -1 or @layers[-1][i].value > @layers[-1][max].value
                max = i
            end
        end
        return nil if max == -1
        return @dataset[max].output
    end

    def computed_response
        return @dataset[@current_response]
    end

    def current_input
        return @current_input
    end

    def dataset_size
        return @dataset.size
    end

end
