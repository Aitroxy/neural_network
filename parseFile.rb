def parse_data(filename)
    records = []
    current_record = {}

    data = ""
    File.open(filename, 'r') do |file|
      data = file.read
    end

    lines = data.strip.split("\n")
    lines.each do |line|
      if line.start_with?("RES:") || line.start_with?("CHECKMATE:") || line.start_with?("FEN:")
        key, value = line.split(": ")
        if key == "FEN"
          # Extract only the initial part of the FEN string before the space
          value = value.split[0]
        end
        current_record[key] = value
      elsif line.strip.empty?  # Stop recording if an empty line is encountered
        unless current_record.empty?
          records.append(current_record)
          current_record = {}
        end
      end
    end

    unless current_record.empty?
      records.append(current_record)
      current_record = {}
    end

    records
  end
