#lang htdp/asl

;; Tests for interval forms in ASL typed structs, including their setters,
;; and `:` declarations.
;; Under raco test a violation raises, so check-error catches it.

(require sludges)

(define-struct restaurant [(name String) (rating (integer-from-to 1 10))])

(define r (make-restaurant "Positano" 7))
(check-expect (restaurant-rating r) 7)
(check-error (make-restaurant "Positano" 0)
             "expected a value in (integer-from-to 1 10), but got 0")
(check-error (set-restaurant-rating! r 11)
             "expected a value in (integer-from-to 1 10), but got 11")

(: rate! (Restaurant (integer-from-to 1 10) -> Void))
(define (rate! x n) (set-restaurant-rating! x n))
(check-expect (begin (rate! r 9) (restaurant-rating r)) 9)
(check-error (rate! r 0) "expected a value in (integer-from-to 1 10), but got 0")
