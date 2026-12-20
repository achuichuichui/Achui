;;; cad_script.lsp — Building outline (plan view)
;;; Dimensions are prompted at run time (defaults: length 20 m, width 10 m, height 5 m).
;;; Units: meters
;;;
;;; Usage:
;;;   (load "cad_script.lsp")
;;;   BUILDING-OUTLINE
;;;   -> Length <20>:  Width <10>:  Height <5>:   (Enter accepts the default)
;;;
;;; What it draws:
;;;   1. Layer BUILDING-OUTLINE (created and set current)
;;;   2. Footprint rectangle len x wid
;;;   3. Linear dimensions for len and wid
;;;   4. Text label showing len x wid x hgt
;;;   All geometry and annotations follow the entered values.

(defun C:BUILDING-OUTLINE
  ( / len wid hgt fmt)
  ;; Compact formatting: integers print without a trailing ".00".
  (setq fmt
    (lambda (x)
      (if (equal x (fix x) 1e-8)
        (itoa (fix x))
        (rtos x 2 2)
      )
    )
  )

  ;; 1. Prompt for dimensions. Pressing Enter (nil) uses the default.
  (setq len (getreal "\nLength <20>: "))
  (if (null len) (setq len 20.0))
  (setq wid (getreal "\nWidth <10>: "))
  (if (null wid) (setq wid 10.0))
  (setq hgt (getreal "\nHeight <5>: "))
  (if (null hgt) (setq hgt 5.0))

  ;; 2. Validate: all three dimensions must be positive.
  ;;    On invalid input, report and quit without drawing anything.
  (if (or (<= len 0.0) (<= wid 0.0) (<= hgt 0.0))
    (princ "\nInvalid input: length, width and height must be positive. Nothing drawn.")
    (progn
      ;; 3. Ensure layer exists and set it current
      (if (not (tblsearch "LAYER" "BUILDING-OUTLINE"))
        (command "_.-LAYER" "_NEW" "BUILDING-OUTLINE" "")
      )
      (setvar "CLAYER" "BUILDING-OUTLINE")

      ;; 4. Building footprint rectangle: len x wid
      (command "_RECTANG" (list 0.0 0.0 0.0) (list len wid 0.0))

      ;; 5. Dimension settings (readable at meter scale)
      (setvar "DIMTXT" 1.5)
      (setvar "DIMASZ" 0.75)
      (setvar "DIMEXO" 0.5)
      (setvar "DIMEXE" 0.75)

      ;; 6. Length dimension (bottom edge): len, centered below the footprint
      (command "_DIMLINEAR"
        (list 0.0 0.0 0.0)
        (list len 0.0 0.0)
        (list (/ len 2.0) (- (* 0.3 wid)) 0.0)
      )

      ;; 7. Width dimension (right edge): wid, centered to the right
      (command "_DIMLINEAR"
        (list len 0.0 0.0)
        (list len wid 0.0)
        (list (+ len (* 0.15 len)) (/ wid 2.0) 0.0)
      )

      ;; 8. Text label — position, height and content all follow the input.
      (command "_TEXT" "J" "M"
        (list (/ len 2.0) (+ wid (* 0.2 wid)) 0.0)
        (* 0.2 wid)
        0.0
        (strcat "Building Outline: " (fmt len) " x " (fmt wid) " x " (fmt hgt) " m")
      )

      ;; 9. Zoom to extents
      (command "_.ZOOM" "_E")

      (princ
        (strcat "\nBuilding outline drawn (" (fmt len) " x " (fmt wid) " x " (fmt hgt) " m).")
      )
    )
  )
  (princ)
)

;;; Load message
(princ "\ncad_script.lsp loaded — run BUILDING-OUTLINE to draw.")
(princ)
