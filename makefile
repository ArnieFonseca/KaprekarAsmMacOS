TARGET = app
FLAGS = -lSystem -syslibroot `xcrun -sdk macosx --show-sdk-path` -e _main -arch arm64

app: $(TARGET).o
	ld -o $(TARGET) $(TARGET).o $(FLAGS)
app.o: $(TARGET).s  $(TARGET).macros.s $(TARGET).impl.s
	as -g -o $(TARGET).o $(TARGET).s  
run: $(TARGET)
	./$(TARGET)