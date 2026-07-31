@abstract
class_name Dialogue extends Resource

var e : Callable = func(a : int, b : int) -> bool: return a==b
var gt : Callable = func(a : int, b : int) -> bool: return a>b
var lt : Callable = func(a : int, b : int) -> bool: return a<b
var gte : Callable = func(a : int, b : int) -> bool: return a>=b
var lte : Callable = func(a : int, b : int) -> bool: return a<=b

const END : int = -1
const ADD : int = 0
const REMOVE : int = 1

@abstract func get_conversations() -> Array[Dictionary]
