class Hey
    def initialize(name)
        @name = name
    end

    def talk
        puts "Hey #{@name}!"
    end
end

a = Hey.new("John")
File.write("dump_john", Marshal.dump(a))
b = Marshal.load(File.read("dump_john"))
b.talk