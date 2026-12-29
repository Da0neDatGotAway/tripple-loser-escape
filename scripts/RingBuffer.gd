class_name RingBuffer
extends Object

const SAFETY:int = 1
const CAPACITY:int = 4 + SAFETY
var buf:Array[Array]
var head:int = 0
var tail:int = 0

func _init():
	buf.resize(CAPACITY)

func add(frame:Array):
	if _increment(head) == tail: # full
		_comsume_extra()
	if is_low():
		_produce_extra(frame)
	buf[head]=frame
	head = _increment(head)

func _comsume_extra():
	#print( "RingBuffer: consume_extra")
	var next_index = _increment(tail)
	buf[next_index] = _interpolate(buf[tail], buf[next_index],0.5)
	tail = next_index

func _produce_extra(frame:Array):
	#print("RingBuffer: produce_extra")
	var first_frame = _interpolate(buf[tail],frame, 0.33) # assume only one frame exists tail should point at it
	var second_frame = _interpolate(buf[tail],frame, 0.66) # assume only one frame exists tail should point at it
	buf[head]=first_frame
	head = _increment(head)
	buf[head] = second_frame
	head = _increment(head)

func _interpolate(from:Array, _to:Array, _percentage:float) -> Array:
	return from

func _increment(index:int)->int:
	index += 1
	if index == CAPACITY: # avoid modulus
		index = 0
	return index

func remove() -> Array:
	var frame : Array = buf[tail]
	if is_empty() or is_low():
		frame = []
	else:
		tail = _increment(tail)
	return frame

func is_empty() -> bool:
	return tail == head

func is_low() -> bool:
	return _increment(tail) == head
