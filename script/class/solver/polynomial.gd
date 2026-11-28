extends Object
class_name Polynomial

class Roots:
	var count: int = 0
	var inner: PackedFloat64Array = []
	
	func _init(roots: PackedFloat64Array = []):
		self.inner = roots
		self.count = roots.size()


static func quadratic_roots(a: float, b: float, c: float) -> Roots:
	var disc := b * b - 4 * a * c
	if disc < 0 :
		return Roots.new()
	elif disc < 1e-9:
		return Roots.new([ -b / ( 2 * a ) ])
	else:
		return Roots.new([ ( -b - disc ) / ( 2 * a ), ( -b + disc ) / ( 2 * a ), ])
