#lang htdp/isl+

;; Tests for interval forms nested inside other signatures, in `:`, typed
;; struct fields, and define-type.  Under raco test a violation raises, so
;; check-error catches it.

(require sludges)

;; Inside ListOf, as an argument and as a result.
(: total ((ListOf (integer-from-to 1 3)) -> (integer-to 6)))
(define (total l) (foldr + 0 l))

(check-expect (total (list 1 2 3)) 6)
(check-error (total (list 1 4)) "expected a value in (integer-from-to 1 3), but got 4")
(check-error (total (list 3 3 3)) "expected a value in (integer-to 6), but got 9")

;; Inside a type constructor and one-of.
(: p (PosnOf (integer-from 0) (one-of (integer-to -1) String)))
(define p (make-posn 3 "a"))
(check-expect (posn-x p) 3)

(: pick (Boolean -> (one-of (integer-to -1) String)))
(define (pick b) (if b -1 0))
(check-expect (pick #true) -1)
(check-error (pick #false))

;; In a struct field, nested.
(define-struct bag [(items (ListOf (integer-from-to 1 3)))])
(check-expect (bag-items (make-bag (list 1 2))) (list 1 2))
(check-error (bag-items (make-bag (list 1 4)))
             "expected a value in (integer-from-to 1 3), but got 4")

;; In define-type, nested: this used to be a syntax error too.
(define-type Small (ListOf (integer-from-to 1 3)))
(: small Small)
(define small (list 1 3))
(check-expect small (list 1 3))

;; In a local declaration, which the student languages ignore anyway.
(: twice (Number -> Number))
(define (twice n)
  (local [(: double ((integer-from 0) -> Number))
          (define (double k) (* 2 k))]
    (double n)))
(check-expect (twice 3) 6)

;; enum takes values, not signatures, so its operands are left alone.
(: answer (enum 1 2 3))
(define answer 2)
(check-expect answer 2)

;; Invalid bounds are reported when the signature is first used.
(: bad ((integer-from-to 5 1) -> Number))
(define (bad x) x)
(check-error (bad 3) "integer-from-to: lower bound 5 must be <= upper bound 1")
