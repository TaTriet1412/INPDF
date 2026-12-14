;;; =====================================================================
;;;  TCT.lsp  -  Trich Chi Tiet (Extract Detail) cho AutoCAD
;;;  Lenh: TCT          Di kem: TCT.dcl (dat cung thu muc)
;;;  Chuc nang:
;;;    - Chon vung trich theo bien dang Hinh chu nhat hoac Hinh tron
;;;    - Scale chi tiet dung ti le k (VD: k=2 -> 100x200 thanh 200x400)
;;;    - Loai bo dim cu trong chi tiet duoc trich, dim lai theo ti le 1/k
;;;      (giu nguyen kieu mau DimStyle hien hanh, chi doi gia tri do)
;;;    - Xuat chi tiet ra file .dwg vao thu muc output mac dinh hoac tuy chon
;;; =====================================================================
(vl-load-com)

(setq *tct-regkey* "HKEY_CURRENT_USER\\Software\\TCT_FREE")

;;; ---------------------------------------------------------------------
;;; Ngon ngu / Language (thuan ASCII cho command line & alert)
;;; ---------------------------------------------------------------------
(setq *tct-vi*
  '((nodcl     . "Khong tim thay TCT.dcl.\nHay chi duong dan toi file TCT.dcl (cung thu muc voi TCT.lsp).")
    (dclerr    . "Loi nap hop thoai TCT.")
    (badscale  . "He so Scale phai la so duong > 0 (vi du: 2 hoac 2.5).")
    (mkdir     . "Khong tao duoc thu muc xuat:\n")
    (browse    . "Chon thu muc xuat file chi tiet (.dwg)")
    (c-r1      . "\nChon goc thu nhat cua vung trich: ")
    (c-r2      . "\nChon goc doi dien cua vung trich: ")
    (c-cc      . "\nChon tam hinh tron vung trich: ")
    (c-cr      . "\nNhap ban kinh hoac keo chon diem tren duong tron: ")
    (c-empty   . "\nKhong co doi tuong nao trong vung chon.")
    (c-move    . "\nChon vi tri dat chi tiet da trich: ")
    (c-diminfo . "\nDa loai bo dim cu trong chi tiet. Giu nguyen DimStyle hien tai, DIMLFAC = ")
    (c-dim1    . "\n[DIM] Chon diem 1 de do [A=Do xien / L=Do thang] <Enter ket thuc>: ")
    (c-dim2    . "\n[DIM] Chon diem 2: ")
    (c-dimloc  . "\n[DIM] Chon vi tri dat duong kich thuoc: ")
    (c-dimmode . "\n[DIM] Che do do: ")
    (c-expok   . "\nDa xuat file chi tiet: ")
    (c-expfail . "\nKhong xuat duoc file (file co the dang mo): ")
    (c-done    . "\nHOAN THANH trich chi tiet (Scale = ")
    (c-err     . "\nLoi: ")
   )
)
(setq *tct-en*
  '((nodcl     . "TCT.dcl not found.\nPlease locate TCT.dcl (same folder as TCT.lsp).")
    (dclerr    . "Cannot load the TCT dialog.")
    (badscale  . "Scale factor must be a positive number > 0 (e.g. 2 or 2.5).")
    (mkdir     . "Cannot create output folder:\n")
    (browse    . "Select output folder for detail file (.dwg)")
    (c-r1      . "\nPick first corner of detail region: ")
    (c-r2      . "\nPick opposite corner of detail region: ")
    (c-cc      . "\nPick center of circular detail region: ")
    (c-cr      . "\nSpecify radius or pick a point on the circle: ")
    (c-empty   . "\nNo objects found inside the selected region.")
    (c-move    . "\nSpecify placement point for the extracted detail: ")
    (c-diminfo . "\nRemoved old dims in detail. Keeping current DimStyle, DIMLFAC = ")
    (c-dim1    . "\n[DIM] Pick first point [A=Aligned / L=Linear] <Enter to finish>: ")
    (c-dim2    . "\n[DIM] Pick second point: ")
    (c-dimloc  . "\n[DIM] Specify dimension line location: ")
    (c-dimmode . "\n[DIM] Dim mode: ")
    (c-expok   . "\nExported detail file: ")
    (c-expfail . "\nCannot export file (it may be open): ")
    (c-done    . "\nDONE extracting detail (Scale = ")
    (c-err     . "\nError: ")
   )
)

(defun tct:t (key / r)
  (setq r (cdr (assoc key (if (= *tct-lang* "en") *tct-en* *tct-vi*))))
  (if r r "")
)

;;; ---------------------------------------------------------------------
;;; Tien ich chung
;;; ---------------------------------------------------------------------
(defun tct:get (name def / v)
  (setq v (vl-registry-read *tct-regkey* name))
  (if (and v (= (type v) 'STR) (/= v "")) v def)
)
(defun tct:put (name val)
  (vl-registry-write *tct-regkey* name (if val val ""))
)

(defun tct:addslash (p)
  (if (and p (/= p "") (/= (substr p (strlen p)) "\\")) (strcat p "\\") p)
)

(defun tct:mkdirs (p / parent)
  (setq p (vl-string-right-trim "\\" p))
  (if (and (/= p "") (not (vl-file-directory-p p)))
    (progn
      (setq parent (vl-filename-directory p))
      (if (and parent (/= parent p)) (tct:mkdirs parent))
      (vl-mkdir p)
    )
  )
  (vl-file-directory-p p)
)

(defun tct:dwgname (s)
  (setq s (vl-string-trim " " s))
  (if (= s "") (setq s "ChiTiet_01"))
  (if (/= (strcase (vl-filename-extension s) t) ".dwg") (strcat s ".dwg") s)
)

;; Tang so thu tu trong ten file (vd: ChiTiet_01.dwg -> ChiTiet_02.dwg)
(defun tct:next-fname (fname / base ext i digits prefix n ns)
  (setq base (vl-filename-base fname)
        ext  (vl-filename-extension fname))
  (if (= ext "") (setq ext ".dwg"))
  (setq i (strlen base))
  (while (and (> i 0) (<= 48 (ascii (substr base i 1)) 57))
    (setq i (1- i))
  )
  (if (< i (strlen base))
    (progn
      (setq prefix (substr base 1 i)
            digits (substr base (1+ i))
            n      (1+ (atoi digits))
            ns     (itoa n))
      (while (< (strlen ns) (strlen digits)) (setq ns (strcat "0" ns)))
      (strcat prefix ns ext)
    )
    (strcat base "_02" ext)
  )
)

;; Dinh dang he so scale thanh chuoi ten DimStyle hop le (vd: 2.5 -> "2_5")
(defun tct:fmt-scale (k / s)
  (setq s (rtos k 2 4))
  (if (vl-string-search "." s)
    (setq s (vl-string-right-trim "." (vl-string-right-trim "0" s))))
  (while (vl-string-search "." s)
    (setq s (vl-string-subst "_" "." s)))
  s
)

(defun tct:add-support (dir / acad)
  (if (and dir (= (type dir) 'STR) (vl-file-directory-p dir))
    (progn
      (setq dir (vl-string-right-trim "\\" dir) acad (getenv "ACAD"))
      (if (not (vl-string-search (strcase dir) (strcase acad)))
        (setenv "ACAD" (strcat acad ";" dir)))
    )
  )
)

;;; ---------------------------------------------------------------------
;;; Tao hinh hoc (LWPOLYLINE chu nhat / da giac tron 64 canh / CIRCLE)
;;; ---------------------------------------------------------------------
(defun tct:make-rect-pline (p1 p2 / x1 y1 x2 y2)
  (setq x1 (car p1) y1 (cadr p1)
        x2 (car p2) y2 (cadr p2))
  (entmakex
    (list
      '(0 . "LWPOLYLINE")
      '(100 . "AcDbEntity")
      '(100 . "AcDbPolyline")
      '(90 . 4)
      '(70 . 1)
      (list 10 x1 y1)
      (list 10 x2 y1)
      (list 10 x2 y2)
      (list 10 x1 y2)
    )
  )
)

(defun tct:circle-pts (pc r n / i ang pts)
  (setq i 0)
  (repeat n
    (setq ang (* (/ (* 2.0 pi) n) i)
          pts (cons (list (+ (car pc) (* r (cos ang)))
                          (+ (cadr pc) (* r (sin ang))))
                    pts)
          i   (1+ i))
  )
  (reverse pts)
)

(defun tct:make-poly (pts / lst)
  (setq lst (list '(0 . "LWPOLYLINE")
                  '(100 . "AcDbEntity")
                  '(100 . "AcDbPolyline")
                  (cons 90 (length pts))
                  '(70 . 1)))
  (foreach p pts
    (setq lst (append lst (list (list 10 (car p) (cadr p)))))
  )
  (entmakex lst)
)

(defun tct:make-circle (pc r)
  (entmakex
    (list
      '(0 . "CIRCLE")
      '(100 . "AcDbEntity")
      '(100 . "AcDbCircle")
      (cons 10 (list (car pc) (cadr pc) 0.0))
      (cons 40 r)
    )
  )
)

;;; ---------------------------------------------------------------------
;;; Tinh he so DIMLFAC moi & ep truc tiep LinearScaleFactor len tung Dim
;;; (thang ca child DimStyle $0, giu nguyen 100% kieu mau DimStyle)
;;; ---------------------------------------------------------------------
(defun tct:calc-lfac (oldlfac k / base)
  (setq base (if (and oldlfac (> oldlfac 0.0)) oldlfac 1.0))
  (/ base k)
)

(defun tct:apply-dim-lfac (prev lfac / e obj)
  (setq e (if prev (entnext prev) (entlast)))
  (while e
    (if (= (cdr (assoc 0 (entget e))) "DIMENSION")
      (progn
        (setq obj (vlax-ename->vla-object e))
        (if (vlax-property-available-p obj 'LinearScaleFactor t)
          (progn
            (vl-catch-all-apply 'vla-put-LinearScaleFactor (list obj lfac))
            (vl-catch-all-apply 'vla-Update (list obj))
            (entupd e)
          )
        )
      )
    )
    (setq e (entnext e))
  )
)

;;; ---------------------------------------------------------------------
;;; Cai dat nguoi dung & hop thoai DCL
;;; ---------------------------------------------------------------------
(defun tct:default-output (/ p)
  (setq p (getvar "DWGPREFIX"))
  (if (or (null p) (= p "")) (setq p (getvar "MYDOCUMENTSPREFIX")))
  (strcat (tct:addslash p) "output\\")
)

(defun tct:load-settings (/ curdwg)
  (setq *tct-lang*   (tct:get "lang"   "vi")
        *tct-shape*  (tct:get "shape"  "rect")
        *tct-border* (tct:get "border" "1")
        *tct-scale*  (tct:get "scale"  "2")
        *tct-usedim* (tct:get "usedim" "dim_redim")
        *tct-export* (tct:get "export" "1")
  )
  ;; Tuong thich nguoc voi cai dat cu (dim_yes / dim_no)
  (cond
    ((= *tct-usedim* "dim_yes") (setq *tct-usedim* "dim_redim"))
    ((= *tct-usedim* "dim_no")  (setq *tct-usedim* "dim_keep"))
    ((not (member *tct-usedim* '("dim_redim" "dim_clean" "dim_keep")))
     (setq *tct-usedim* "dim_redim"))
  )
  (setq curdwg (strcat (getvar "DWGPREFIX") (getvar "DWGNAME")))
  (if (/= *tct-lastdwg* curdwg)
    (setq *tct-lastdwg* curdwg
          *tct-folder*  (tct:get "folder" (tct:default-output))
          *tct-fname*   "ChiTiet_01.dwg")
  )
  (if (or (null *tct-folder*) (= (vl-string-trim " " *tct-folder*) ""))
    (setq *tct-folder* (tct:default-output)))
  (if (or (null *tct-fname*) (= (vl-string-trim " " *tct-fname*) ""))
    (setq *tct-fname* "ChiTiet_01.dwg"))
)

(defun tct:save-settings ()
  (tct:put "lang"   *tct-lang*)
  (tct:put "shape"  *tct-shape*)
  (tct:put "border" *tct-border*)
  (tct:put "scale"  *tct-scale*)
  (tct:put "usedim" *tct-usedim*)
  (tct:put "export" *tct-export*)
  (tct:put "folder" *tct-folder*)
)

(defun tct:find-dcl (/ f)
  (setq f (findfile "TCT.dcl"))
  (if (null f)
    (progn
      (setq f (tct:get "dclpath" nil))
      (if (and f (not (findfile f))) (setq f nil))
    )
  )
  (if (null f)
    (progn
      (alert (tct:t 'nodcl))
      (setq f (getfiled "Chon file TCT.dcl" "TCT.dcl" "dcl" 0))
      (if f
        (progn
          (tct:put "dclpath" f)
          (tct:add-support (vl-filename-directory f))
        )
      )
    )
  )
  f
)

(defun tct:browse (/ sh f p)
  (setq sh (vlax-create-object "Shell.Application"))
  (if sh
    (progn
      (setq f (vl-catch-all-apply 'vlax-invoke-method
                (list sh 'BrowseForFolder 0 (tct:t 'browse) 81)))
      (if (and f (not (vl-catch-all-error-p f)))
        (progn
          (setq p (vl-catch-all-apply
                    '(lambda () (vlax-get-property (vlax-get-property f 'Self) 'Path))))
          (vlax-release-object f)
        )
      )
      (vlax-release-object sh)
    )
  )
  (if (and p (= (type p) 'STR) (vl-file-directory-p p)) (tct:addslash p))
)

(defun tct:update-modes (/ dis)
  (setq dis (if (= (get_tile "export") "1") 0 1))
  (mode_tile "folder" dis)
  (mode_tile "browse" dis)
  (mode_tile "fname"  dis)
)

(defun tct:read-tiles ()
  (setq *tct-shape*  (get_tile "shape")
        *tct-border* (get_tile "border")
        *tct-scale*  (vl-string-trim " " (get_tile "scale"))
        *tct-usedim* (get_tile "usedim")
        *tct-export* (get_tile "export")
        *tct-folder* (vl-string-trim " " (get_tile "folder"))
        *tct-fname*  (vl-string-trim " " (get_tile "fname")))
)

(defun tct:init-tiles ()
  (set_tile "lang"   *tct-lang*)
  (set_tile "shape"  *tct-shape*)
  (set_tile "border" *tct-border*)
  (set_tile "scale"  *tct-scale*)
  (set_tile "usedim" *tct-usedim*)
  (set_tile "export" *tct-export*)
  (set_tile "folder" *tct-folder*)
  (set_tile "fname"  *tct-fname*)
  (tct:update-modes)

  (action_tile "lang"
    "(if (/= $value *tct-lang*) (progn (tct:read-tiles) (setq *tct-lang* $value) (tct:put \"lang\" *tct-lang*) (setq *tct-pos* (done_dialog 3))))")
  (action_tile "s1"  "(set_tile \"scale\" \"1\")")
  (action_tile "s2"  "(set_tile \"scale\" \"2\")")
  (action_tile "s3"  "(set_tile \"scale\" \"3\")")
  (action_tile "s5"  "(set_tile \"scale\" \"5\")")
  (action_tile "s10" "(set_tile \"scale\" \"10\")")
  (action_tile "export" "(tct:update-modes)")
  (action_tile "browse"
    "(if (setq tmp (tct:browse)) (set_tile \"folder\" tmp))")
  (action_tile "accept"
    "(tct:read-tiles) (if (<= (atof *tct-scale*) 0.0) (alert (tct:t 'badscale)) (done_dialog 1))")
  (action_tile "cancel" "(done_dialog 0)")
)

;;; ---------------------------------------------------------------------
;;; Thuc thi trich chi tiet
;;; ---------------------------------------------------------------------
(defun tct:run (/ k oldos oldlfac newlfac flt p1 p2 pc r pts ss basept clipent
                  blk frameent ssmove lastent prevdim e dimcmd pt1 pt2 ssout folder outfile inspt)
  (setq k       (atof *tct-scale*)
        oldos   (getvar "OSMODE")
        oldlfac (getvar "DIMLFAC")
        ;; Loc doi tuong theo che do Muc 3:
        ;;   dim_redim : bo DIMENSION cu de dim lai theo ti le
        ;;   dim_clean : bo toan bo DIMENSION va TEXT/MTEXT trong chi tiet
        ;;   dim_keep  : giu lai toan bo doi tuong trong vung quet
        flt     (cond
                  ((= *tct-usedim* "dim_redim")
                   '((-4 . "<NOT") (0 . "DIMENSION") (-4 . "NOT>")))
                  ((= *tct-usedim* "dim_clean")
                   '((-4 . "<NOT") (0 . "DIMENSION,TEXT,MTEXT") (-4 . "NOT>")))
                  (t nil)))

  ;; 1. Chon vung can trich theo bien dang
  (if (= *tct-shape* "circle")
    (progn
      (setq pc (getpoint (tct:t 'c-cc)))
      (if pc (setq r (getdist pc (tct:t 'c-cr))))
      (if (and pc r (> r 0.0))
        (progn
          (setq pts (tct:circle-pts pc r 64)
                basept (list (car pc) (cadr pc) 0.0)
                ss (if flt (ssget "_CP" pts flt) (ssget "_CP" pts)))
        )
      )
    )
    (progn
      (setq p1 (getpoint (tct:t 'c-r1)))
      (if p1 (setq p2 (getcorner p1 (tct:t 'c-r2))))
      (if (and p1 p2 (not (equal p1 p2 1e-6)))
        (progn
          (setq basept (list (* 0.5 (+ (car p1) (car p2)))
                             (* 0.5 (+ (cadr p1) (cadr p2)))
                             0.0)
                ss (if flt (ssget "_C" p1 p2 flt) (ssget "_C" p1 p2)))
        )
      )
    )
  )

  (if (or (null ss) (= (sslength ss) 0))
    (princ (tct:t 'c-empty))
    (progn
      ;; 2. Tat Osnap, tao bien cat, nhan ban Block va XCLIP
      (setvar "OSMODE" 0)
      (if (= *tct-shape* "circle")
        (setq clipent (tct:make-poly pts))
        (setq clipent (tct:make-rect-pline p1 p2))
      )

      (vl-cmdf "_.COPYBASE" basept ss "")
      (vl-cmdf "_.PASTEBLOCK" basept)
      (setq blk (entlast))

      (vl-cmdf "_.XCLIP" blk "" "_N" "_S" clipent)

      ;; 3. Scale Block va tao khung vien (neu bat)
      (if (/= k 1.0)
        (vl-cmdf "_.SCALE" blk "" basept k)
      )

      (if (= *tct-border* "1")
        (if (= *tct-shape* "circle")
          (progn
            (entdel clipent)
            (setq frameent (tct:make-circle basept (* r k)))
          )
          (progn
            (if (/= k 1.0) (vl-cmdf "_.SCALE" clipent "" basept k))
            (setq frameent clipent)
          )
        )
        (entdel clipent)
      )

      ;; 4. Bat lai Osnap, di chuyen chi tiet den vi tri dat (dung command + pause on dinh)
      (setvar "OSMODE" oldos)
      (setq ssmove (ssadd blk))
      (if frameent (ssadd frameent ssmove))
      (princ (tct:t 'c-move))
      (command "_.MOVE" ssmove "" basept pause)
      (while (> (getvar "CMDACTIVE") 0) (command pause))

      ;; Gom tap doi tuong xuat file (Block + khung vien)
      (setq ssout (ssadd blk))
      (if frameent (ssadd frameent ssout))

      ;; 5. Dim lai theo ti le (chi chay khi chon Muc 3 -> lua chon 1: dim_redim)
      (if (= *tct-usedim* "dim_redim")
        (progn
          (setq newlfac (tct:calc-lfac oldlfac k)
                dimcmd  "_.DIMLINEAR")
          (setvar "DIMLFAC" newlfac)
          (princ (strcat (tct:t 'c-diminfo) (rtos newlfac 2 4)
                         " (" (getvar "DIMSTYLE") ")"))
          (setq lastent (entlast))
          (setq pt1 t)
          (while pt1
            (initget "A L")
            (setq pt1 (getpoint (tct:t 'c-dim1)))
            (cond
              ((null pt1) nil)
              ((= pt1 "A")
               (setq dimcmd "_.DIMALIGNED")
               (princ (strcat (tct:t 'c-dimmode) "DIMALIGNED")))
              ((= pt1 "L")
               (setq dimcmd "_.DIMLINEAR")
               (princ (strcat (tct:t 'c-dimmode) "DIMLINEAR")))
              (t
               (if (setq pt2 (getpoint pt1 (tct:t 'c-dim2)))
                 (progn
                   (setq prevdim (entlast))
                   (princ (tct:t 'c-dimloc))
                   (command dimcmd pt1 pt2 pause)
                   (while (> (getvar "CMDACTIVE") 0) (command pause))
                   ;; Ep truc tiep LinearScaleFactor = newlfac len doi tuong dim vua tao
                   (tct:apply-dim-lfac prevdim newlfac)
                 )
               ))
            )
          )
          ;; Khoi phuc lai DIMLFAC goc de khong anh huong ban ve chinh
          (setvar "DIMLFAC" oldlfac)
          ;; Them cac duong dim vua do vao tap xuat file
          (setq e (entnext lastent))
          (while e
            (ssadd e ssout)
            (setq e (entnext e))
          )
        )
      )

      ;; 6. Xuat file .dwg vao thu muc output (neu bat)
      (if (= *tct-export* "1")
        (progn
          (setq folder (if (= *tct-folder* "") (tct:default-output) (tct:addslash *tct-folder*)))
          (if (not (tct:mkdirs folder))
            (alert (strcat (tct:t 'mkdir) folder))
            (progn
              (setq outfile (strcat folder (tct:dwgname *tct-fname*)))
              (if (and (findfile outfile) (not (vl-file-delete outfile)))
                (princ (strcat (tct:t 'c-expfail) outfile))
                (progn
                  (setq inspt (cdr (assoc 10 (entget blk))))
                  (setvar "OSMODE" 0)
                  (setvar "FILEDIA" 0)
                  (setvar "EXPERT" 5)
                  (vl-cmdf "_.WBLOCK" outfile "" inspt ssout "")
                  (vl-cmdf "_.OOPS")
                  (setvar "OSMODE" oldos)
                  (if (findfile outfile)
                    (progn
                      (princ (strcat (tct:t 'c-expok) outfile))
                      (setq *tct-fname* (tct:next-fname (tct:dwgname *tct-fname*)))
                    )
                    (princ (strcat (tct:t 'c-expfail) outfile))
                  )
                )
              )
            )
          )
        )
      )

      (princ (strcat (tct:t 'c-done) (rtos k 2 4) ")"))
    )
  )
)

;;; ---------------------------------------------------------------------
;;; Lenh chinh: TCT
;;; ---------------------------------------------------------------------
(defun c:TCT (/ dcl id what olderr oldvars tmp)
  (setq *tct-doc* (vla-get-ActiveDocument (vlax-get-acad-object))
        *tct-pos* nil)
  (setq oldvars (mapcar '(lambda (v) (cons v (getvar v)))
                        '("CMDECHO" "OSMODE" "FILEDIA" "EXPERT" "DIMLFAC")))
  (setq olderr *error*)
  (defun *error* (msg)
    (if (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*"))
      (princ (strcat (tct:t 'c-err) msg)))
    (foreach v oldvars (vl-catch-all-apply 'setvar (list (car v) (cdr v))))
    (vla-EndUndoMark *tct-doc*)
    (setq *error* olderr)
    (princ)
  )

  (vla-StartUndoMark *tct-doc*)
  (setvar "CMDECHO" 0)
  (tct:load-settings)

  (if (and (setq dcl (tct:find-dcl)) (> (setq id (load_dialog dcl)) 0))
    (progn
      (setq what 3)
      (while (>= what 2)
        (if (not (if *tct-pos*
                   (new_dialog (if (= *tct-lang* "en") "tct_en" "tct_vi") id "" *tct-pos*)
                   (new_dialog (if (= *tct-lang* "en") "tct_en" "tct_vi") id)))
          (progn (alert (tct:t 'dclerr)) (exit)))
        (tct:init-tiles)
        (setq what (start_dialog))
      )
      (unload_dialog id)
      (if (= what 1)
        (progn
          (tct:save-settings)
          (tct:run)
        )
      )
    )
  )

  (foreach v oldvars (vl-catch-all-apply 'setvar (list (car v) (cdr v))))
  (vla-EndUndoMark *tct-doc*)
  (setq *error* olderr)
  (princ)
)

;;; ---------------------------------------------------------------------
;;; Lenh phu: TCTD - Do dim bo sung theo ti le scale vua trich (giu nguyen DimStyle)
;;; ---------------------------------------------------------------------
(defun c:TCTD (/ olderr oldvars k kdef oldlfac newlfac dimcmd pt1 pt2 prevdim)
  (setq oldvars (mapcar '(lambda (v) (cons v (getvar v))) '("CMDECHO" "DIMLFAC")))
  (setq olderr *error*)
  (defun *error* (msg)
    (if (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*"))
      (princ (strcat "\nLoi: " msg)))
    (foreach v oldvars (vl-catch-all-apply 'setvar (list (car v) (cdr v))))
    (setq *error* olderr)
    (princ)
  )
  (setvar "CMDECHO" 0)
  (setq kdef (atof (tct:get "scale" "2")))
  (if (<= kdef 0.0) (setq kdef 2.0))
  (setq k (getreal (strcat "\nNhap he so Scale chi tiet <" (rtos kdef 2 4) ">: ")))
  (if (null k) (setq k kdef))
  (if (> k 0.0)
    (progn
      (setq oldlfac (getvar "DIMLFAC")
            newlfac (tct:calc-lfac oldlfac k)
            dimcmd  "_.DIMLINEAR")
      (setvar "DIMLFAC" newlfac)
      (princ (strcat "\n[TCTD] Giu nguyen DimStyle (" (getvar "DIMSTYLE")
                     "), DIMLFAC = " (rtos newlfac 2 4)))
      (setq pt1 t)
      (while pt1
        (initget "A L")
        (setq pt1 (getpoint "\n[DIM] Chon diem 1 [A=Do xien / L=Do thang] <Enter ket thuc>: "))
        (cond
          ((null pt1) nil)
          ((= pt1 "A") (setq dimcmd "_.DIMALIGNED") (princ "\n[DIM] Che do: DIMALIGNED"))
          ((= pt1 "L") (setq dimcmd "_.DIMLINEAR")  (princ "\n[DIM] Che do: DIMLINEAR"))
          (t
           (if (setq pt2 (getpoint pt1 "\n[DIM] Chon diem 2: "))
             (progn
               (setq prevdim (entlast))
               (princ "\n[DIM] Chon vi tri dat duong kich thuoc: ")
               (command dimcmd pt1 pt2 pause)
               (while (> (getvar "CMDACTIVE") 0) (command pause))
               (tct:apply-dim-lfac prevdim newlfac)
             )
           ))
        )
      )
    )
  )
  (foreach v oldvars (vl-catch-all-apply 'setvar (list (car v) (cdr v))))
  (setq *error* olderr)
  (princ)
)

(princ "\nTCT (Trich Chi Tiet) da nap / loaded. Go lenh / Type: TCT (hoac TCTD de do dim theo ti le)")
(princ)

