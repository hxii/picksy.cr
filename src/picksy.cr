require "crt"

class Picksy
  @options : Hash(String, String)
  @prompt : String | Nil = "Please select an option: "
  @selection : Int32 = 0
  @start_index : NamedTuple(x: Int32, y: Int32) = {x: 2, y: 2}
  @show_current_selection : Bool = false
  @show_keys : Bool = false
  @show_values : Bool = true

  enum Key : Int32
    ArrowUp   = 259
    ArrowDown = 258
    Escape    =  27
    Enter     =  13
  end

  def initialize(@options); end

  def start_at_index(x : Int32, y : Int32)
    @start_index = {x: x, y: y}
    self
  end

  def with_show_current(show : Bool = true)
    @show_current_selection = show
    self
  end

  def with_prompt(prompt : String? = nil)
    @prompt = prompt
    self
  end

  def with_show_values(show : Bool = true)
    @show_values = show
    self
  end

  def with_show_keys(show : Bool = false)
    @show_keys = show
    self
  end

  def query
    begin
      window = Crt::Window.new
      window.clear
      render(window)
      loop do
        case character = window.getch
        when 'q'.ord, Key::Escape.value
          break
        when Key::ArrowUp.value
          @selection = (@selection - 1).clamp(0, @options.size - 1)
        when Key::ArrowDown.value
          @selection = (@selection + 1).clamp(0, @options.size - 1)
        when Key::Enter.value
          return @options.keys[@selection]
        else
        end
        render(window)
      end
    ensure
      Crt.done
    end
  end

  private def render(window : Crt::Window)
    window.clear
    Crt.init
    @prompt.try do |prompt|
      window.print(@start_index[:x], @start_index[:y], prompt)
    end
    @options.each_with_index do |(key, value), index|
      item = "#{@show_values ? value : ""} #{@show_keys ? "(" + key + ")" : ""}"
      window.print(@start_index[:x] + 2 + index, @start_index[:y], @selection == index ? "> #{item}" : "  #{item}")
    end

    if @show_current_selection
      current = @options.keys[@selection]
      window.print(@start_index[:x] + 3 + @options.keys.size, @start_index[:y], "Selected: #{current}")
    end

    window.refresh
  end
end
