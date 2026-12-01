#lang htdp/bsl

;; Tests for interval forms written directly in `:` declarations and typed
;; struct fields, outside define-type.  Under raco test a violation raises,
;; so check-error catches it.

(require sludges)

(: clamp ((integer-from-to 1 10) -> (integer-from 0)))
(define (clamp n) (- n 5))

(check-expect (clamp 7) 2)
(check-error (clamp 11) "expected a value in (integer-from-to 1 10), but got 11")
(check-error (clamp 2) "expected a value in (integer-from 0), but got -3")

(define-struct restaurant [(name String) (rating (integer-from-to 1 10))])

(check-expect (restaurant-rating (make-restaurant "Rubina" 8)) 8)
(check-error (make-restaurant "Rubina" 11)
             "expected a value in (integer-from-to 1 10), but got 11")

(: half (number-from<-<to 0 1))
(define half 0.5)
(check-expect half 0.5)
