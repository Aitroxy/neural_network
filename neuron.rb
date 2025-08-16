class Neuron

    attr_accessor :value, :parents, :childs, :value_modified, :bias, :links, :response, :gradient
    attr_reader :id

    def initialize(value, type)
        @@id ||= 0
        @id = @@id
        @@id += 1

        @value = value
        @type = type
        @parents = []
        @childs = []
        @links = []
        @gradient = 0
        @bias = rand(-5..5)

        @response = nil
        @value_modified = false # Only used for visualisation
    end

    def connect_to(neuron)
        # puts "#{@id} -> #{neuron.id}"
        @childs << neuron
        neuron.parents << self
        @links << Link.new(self, neuron)
    end

    def compute
        if @parents.empty?
            puts "Can't compute from no values!"
            return
        end

        # puts "Node #{@id} is computing..."
        sum = @bias
        @parents.each do |parent|
            parent.links.each do |link|
                if link.child == self
                    # puts "Input from node #{link.parent.id} is: #{link.parent.value}"
                    sum += link.parent.value * link.weight
                end
            end
        end
        new_value = AF::sigmoid(sum)
        @value_modified = true if @value != new_value
        @value = new_value
        # puts "# Input from node #{@id} is now: #{@value}"
    end

    def weights
        @parents.map { |parent| parent.links.select { |link| link.child == self }.first.weight }
    end

end