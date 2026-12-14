;;; =====================================================================
;;;  INPDF.lsp  -  In tu dong & gop PDF cho AutoCAD (ban viet lai, khong gioi han)
;;;  Lenh: INPDF          Di kem: INPDF.dcl (dat cung thu muc)
;;;  Chu tieng Viet duoc ma hoa \U+XXXX (file thuan ASCII) -> khong loi font
;;;  tren moi ban AutoCAD, khong phu thuoc LISPSYS hay bang ma Windows.
;;; =====================================================================
(vl-load-com)

(setq *inpdf-regkey* "HKEY_CURRENT_USER\\Software\\INPDF_FREE")

;;; ---------------------------------------------------------------------
;;; Ngon ngu / Language
;;; ---------------------------------------------------------------------
(setq *inpdf-vi*
  '((nosample  . "Chua chon khung")
    (pline     . "Polyline - Layer: ")
    (nodcl     . "Khong tim thay INPDF.dcl.\nHay chi duong dan toi file INPDF.dcl (cung thu muc voi INPDF.lsp).")
    (dclerr    . "Loi nap hop thoai INPDF.")
    (mkdir     . "Khong tao duoc thu muc:\n")
    (unsaved   . "Ban ve chua duoc luu nen khong the gop PDF.\nCac trang se duoc in thanh tung file rieng.")
    (locked    . "Khong ghi de duoc file (co the dang mo):\n")
    (locked2   . "\nCac trang se duoc in thanh tung file rieng.")
    (browse    . "Chon thu muc luu PDF")
    (c-sample  . "\nChon khung ten mau (Block hoac Polyline kin) <Enter de bo qua>: ")
    (c-sampok  . "\nDa chon mau: ")
    (c-bad     . "\nDoi tuong khong phai Block hoac Polyline kin, chon lai.")
    (c-click   . "\nBam chon lan luot tung khung theo thu tu in, Enter de ket thuc.")
    (c-clickn  . "\nChon khung thu ")
    (c-clicke  . " <Enter ket thuc>: ")
    (c-dup     . "\nKhung nay da duoc chon.")
    (c-window  . "\nQuet chon vung chua cac khung can in: ")
    (c-cover   . "\nChon khung BIA (Block/Polyline kin) <Enter bo qua>: ")
    (c-none    . "\nKhong tim thay khung nao de in.")
    (c-found0  . "\nTim thay ")
    (c-found   . " khung. Dang tao thiet lap in...")
    (c-merging . "\nDang gop trang vao: ")
    (c-mfail   . "\nGop PDF bang PUBLISH khong thanh cong, chuyen sang in tung trang.")
    (c-page    . "\nIn trang ")
    (c-done    . "\nHOAN THANH: ")
    (c-pages   . " trang -> ")
    (c-err     . "\nLoi: ")
   )
)
(setq *inpdf-en*
  '((nosample  . "No frame selected")
    (pline     . "Closed polyline - Layer: ")
    (nodcl     . "INPDF.dcl not found.\nPlease locate INPDF.dcl (same folder as INPDF.lsp).")
    (dclerr    . "Cannot load the INPDF dialog.")
    (mkdir     . "Cannot create folder:\n")
    (unsaved   . "The drawing has never been saved, so PDF merging is not possible.\nPages will be plotted as separate files.")
    (locked    . "Cannot overwrite file (it may be open):\n")
    (locked2   . "\nPages will be plotted as separate files.")
    (browse    . "Select PDF output folder")
    (c-sample  . "\nPick sample frame (Block or closed Polyline) <Enter to skip>: ")
    (c-sampok  . "\nSample: ")
    (c-bad     . "\nNot a Block or closed Polyline, try again.")
    (c-click   . "\nPick frames one by one in plot order, Enter to finish.")
    (c-clickn  . "\nPick frame #")
    (c-clicke  . " <Enter to finish>: ")
    (c-dup     . "\nThis frame is already selected.")
    (c-window  . "\nWindow-select the area containing the frames: ")
    (c-cover   . "\nPick COVER frame (Block/closed Polyline) <Enter to skip>: ")
    (c-none    . "\nNo frames found to plot.")
    (c-found0  . "\nFound ")
    (c-found   . " frame(s). Creating plot setups...")
    (c-merging . "\nMerging pages into: ")
    (c-mfail   . "\nPUBLISH merge failed, plotting single pages instead.")
    (c-page    . "\nPlotting page ")
    (c-done    . "\nDONE: ")
    (c-pages   . " page(s) -> ")
    (c-err     . "\nError: ")
   )
)

(defun inpdf:t (key / r)
  (setq r (cdr (assoc key (if (= *inpdf-lang* "en") *inpdf-en* *inpdf-vi*))))
  (if r r "")
)

;;; Them thu muc vao Support File Search Path cua AutoCAD (de tim font SHX, file DCL)
(defun inpdf:add-support (dir / acad)
  (if (and dir (= (type dir) 'STR) (vl-file-directory-p dir))
    (progn
      (setq dir (vl-string-right-trim "\\" dir) acad (getenv "ACAD"))
      (if (not (vl-string-search (strcase dir) (strcase acad)))
        (setenv "ACAD" (strcat acad ";" dir)))
    )
  )
)

;;; ---------------------------------------------------------------------
;;; Tien ich chung
;;; ---------------------------------------------------------------------
(defun inpdf:get (name def / v)
  (setq v (vl-registry-read *inpdf-regkey* name))
  (if (and v (= (type v) 'STR) (/= v "")) v def)
)
(defun inpdf:put (name val)
  (vl-registry-write *inpdf-regkey* name (if val val ""))
)

(defun inpdf:v2l (v / r)
  (setq r (vl-catch-all-apply
            '(lambda () (vlax-safearray->list (vlax-variant-value v)))))
  (if (vl-catch-all-error-p r) nil r)
)

(defun inpdf:pt2d (p / sa)
  (setq sa (vlax-make-safearray vlax-vbDouble '(0 . 1)))
  (vlax-safearray-fill sa (list (car p) (cadr p)))
  (vlax-make-variant sa)
)

(defun inpdf:ss->list (ss / i r)
  (if ss
    (repeat (setq i (sslength ss))
      (setq r (cons (ssname ss (setq i (1- i))) r))
    )
  )
  r
)

;; Thoat ky tu wildcard cho bo loc ssget
(defun inpdf:wcesc (s / r c i)
  (setq r "" i 1)
  (repeat (strlen s)
    (setq c (substr s i 1))
    (setq r (strcat r
                    (if (member c '("#" "@" "." "*" "?" "~" "[" "]" "-" "," "`")) "`" "")
                    c))
    (setq i (1+ i))
  )
  r
)

(defun inpdf:addslash (p)
  (if (and p (/= p "") (/= (substr p (strlen p)) "\\")) (strcat p "\\") p)
)

(defun inpdf:mkdirs (p / parent)
  (setq p (vl-string-right-trim "\\" p))
  (if (and (/= p "") (not (vl-file-directory-p p)))
    (progn
      (setq parent (vl-filename-directory p))
      (if (and parent (/= parent p)) (inpdf:mkdirs parent))
      (vl-mkdir p)
    )
  )
  (vl-file-directory-p p)
)

(defun inpdf:pdfname (s)
  (setq s (vl-string-trim " " s))
  (if (= s "") (setq s "BanVe"))
  (if (/= (strcase (vl-filename-extension s) t) ".pdf") (strcat s ".pdf") s)
)

(defun inpdf:basename (f) (vl-filename-base f))

(defun inpdf:pad (n / s)
  (setq s (itoa n))
  (while (< (strlen s) 3) (setq s (strcat "0" s)))
  s
)

;; Ghi file text: AutoCAD 2021+ ghi UTF-8, ban cu ghi ANSI
(defun inpdf:open-w (f / h)
  (setq h (vl-catch-all-apply 'open (list f "w" "utf8")))
  (if (or (vl-catch-all-error-p h) (null h)) (setq h (open f "w")))
  h
)

;;; ---------------------------------------------------------------------
;;; Doi tuong khung
;;; ---------------------------------------------------------------------
(defun inpdf:effname (en / o r)
  (setq o (vlax-ename->vla-object en))
  (setq r (vl-catch-all-apply 'vla-get-EffectiveName (list o)))
  (if (vl-catch-all-error-p r) (cdr (assoc 2 (entget en))) r)
)

(defun inpdf:closedpl-p (ed / typ fl pts)
  (setq typ (cdr (assoc 0 ed)) fl (cdr (assoc 70 ed)))
  (cond
    ((= typ "LWPOLYLINE")
     (or (= 1 (logand 1 fl))
         (progn
           (setq pts (mapcar 'cdr (vl-remove-if-not '(lambda (x) (= (car x) 10)) ed)))
           (and (>= (length pts) 4)
                (equal (car pts) (last pts) 1e-6)))))
    ((= typ "POLYLINE") (and (= 1 (logand 1 fl)) (zerop (logand 88 fl))))
    (t nil)
  )
)

(defun inpdf:frame-ent-p (en / ed)
  (setq ed (entget en))
  (or (= (cdr (assoc 0 ed)) "INSERT") (inpdf:closedpl-p ed))
)

(defun inpdf:bbox (en / o mn mx r)
  (setq o (vlax-ename->vla-object en))
  (setq r (vl-catch-all-apply 'vla-GetBoundingBox (list o 'mn 'mx)))
  (if (vl-catch-all-error-p r)
    nil
    (list (vlax-safearray->list mn) (vlax-safearray->list mx))
  )
)

(defun inpdf:aspect (bb / w h)
  (setq w (- (car (cadr bb)) (car (car bb)))
        h (- (cadr (cadr bb)) (cadr (car bb))))
  (if (and (> w 1e-9) (> h 1e-9)) (/ (max w h) (min w h)) 0.0)
)

;; Mau khung: (kieu ten-block lop ty-le)
(defun inpdf:make-sample (en / ed bb)
  (setq ed (entget en) bb (inpdf:bbox en))
  (if (= (cdr (assoc 0 ed)) "INSERT")
    (list "BLOCK" (inpdf:effname en) (cdr (assoc 8 ed)) (inpdf:aspect bb))
    (list "PLINE" nil (cdr (assoc 8 ed)) (inpdf:aspect bb))
  )
)

(defun inpdf:sample-text (s)
  (cond
    ((null s) (inpdf:t 'nosample))
    ((= (car s) "BLOCK") (strcat "Block: " (cadr s)))
    (t (strcat (inpdf:t 'pline) (caddr s)))
  )
)

(defun inpdf:filter (s)
  (if (= (car s) "BLOCK")
    (list '(0 . "INSERT") (cons 2 (strcat (inpdf:wcesc (cadr s)) ",`*U*")))
    (list '(-4 . "<OR") '(0 . "LWPOLYLINE") '(0 . "POLYLINE") '(-4 . "OR>")
          (cons 8 (inpdf:wcesc (caddr s))))
  )
)

(defun inpdf:match-p (en s / ed bb a)
  (setq ed (entget en))
  (if (= (car s) "BLOCK")
    (and (= (cdr (assoc 0 ed)) "INSERT")
         (= (strcase (inpdf:effname en)) (strcase (cadr s))))
    (and (inpdf:closedpl-p ed)
         (= (strcase (cdr (assoc 8 ed))) (strcase (caddr s)))
         (setq bb (inpdf:bbox en))
         (setq a (inpdf:aspect bb))
         (< (abs (- a (cadddr s))) (* 0.02 (cadddr s))))
  )
)

;; Khung in: (layout pmin pmax)
(defun inpdf:frame (en layout / bb)
  (if (setq bb (inpdf:bbox en))
    (if (> (inpdf:aspect bb) 0.0) (list layout (car bb) (cadr bb)))
  )
)

(defun inpdf:fw (f) (- (car (caddr f)) (car (cadr f))))
(defun inpdf:fh (f) (- (cadr (caddr f)) (cadr (cadr f))))
(defun inpdf:cx (f) (* 0.5 (+ (car (cadr f)) (car (caddr f)))))
(defun inpdf:ncy (f) (* -0.5 (+ (cadr (cadr f)) (cadr (caddr f)))))

;; Sap xep: bycol=nil -> hang ngang (tren xuong, trai sang phai)
;;          bycol=T   -> cot doc  (trai sang phai, tren xuong)
(defun inpdf:sort (frs bycol / pk sk tol lst rows row base res)
  (if (< (length frs) 2)
    frs
    (progn
      (if bycol
        (setq pk inpdf:cx  sk inpdf:ncy
              tol (* 0.5 (apply 'min (mapcar 'inpdf:fw frs))))
        (setq pk inpdf:ncy sk inpdf:cx
              tol (* 0.5 (apply 'min (mapcar 'inpdf:fh frs))))
      )
      (setq lst (vl-sort frs '(lambda (a b) (< (pk a) (pk b)))))
      (setq base (pk (car lst)) row (list (car lst)))
      (foreach f (cdr lst)
        (if (> (- (pk f) base) tol)
          (setq rows (cons (reverse row) rows) row (list f) base (pk f))
          (setq row (cons f row))
        )
      )
      (setq rows (reverse (cons (reverse row) rows)))
      (foreach r rows
        (setq res (append res (vl-sort r '(lambda (a b) (< (sk a) (sk b))))))
      )
      res
    )
  )
)

(defun inpdf:same-frame-p (a b)
  (and (= (strcase (car a)) (strcase (car b)))
       (equal (cadr a) (cadr b) 1e-6)
       (equal (caddr a) (caddr b) 1e-6))
)

(defun inpdf:layouts (/ r)
  (vlax-for l (vla-get-Layouts *inpdf-doc*)
    (if (/= (strcase (vla-get-Name l)) "MODEL")
      (setq r (cons (cons (vla-get-TabOrder l) (vla-get-Name l)) r))
    )
  )
  (mapcar 'cdr (vl-sort r '(lambda (a b) (< (car a) (car b)))))
)

;;; ---------------------------------------------------------------------
;;; Thong tin may in
;;; ---------------------------------------------------------------------
(defun inpdf:tmpcfg (/ pcs r)
  (setq pcs (vla-get-PlotConfigurations *inpdf-doc*))
  (setq r (vl-catch-all-apply 'vla-Item (list pcs "INPDF_TMP")))
  (if (vl-catch-all-error-p r) (setq r (vla-Add pcs "INPDF_TMP" :vlax-true)))
  (vla-RefreshPlotDeviceInfo r)
  r
)

(defun inpdf:del-cfg (name / r)
  (setq r (vl-catch-all-apply 'vla-Item
            (list (vla-get-PlotConfigurations *inpdf-doc*) name)))
  (if (not (vl-catch-all-error-p r)) (vl-catch-all-apply 'vla-Delete (list r)))
)

(defun inpdf:devices (cfg / l)
  (setq l (vl-remove-if '(lambda (x) (= (strcase x) "NONE"))
                        (inpdf:v2l (vla-GetPlotDeviceNames cfg))))
  ;; dua may in PDF len dau
  (append (vl-remove-if-not '(lambda (x) (wcmatch (strcase x) "*PDF*")) l)
          (vl-remove-if '(lambda (x) (wcmatch (strcase x) "*PDF*")) l))
)

;; tra ve danh sach (canonical . ten-hien-thi)
(defun inpdf:medias (cfg dev / r)
  (setq r (vl-catch-all-apply
            '(lambda ()
               (vla-put-ConfigName cfg dev)
               (vla-RefreshPlotDeviceInfo cfg)
               (mapcar '(lambda (c) (cons c (vla-GetLocaleMediaName cfg c)))
                       (inpdf:v2l (vla-GetCanonicalMediaNames cfg))))))
  (if (vl-catch-all-error-p r) nil r)
)

(defun inpdf:ctbs (cfg / l ext)
  (setq ext (if (= (getvar "PSTYLEMODE") 1) "*.CTB" "*.STB"))
  (setq l (vl-remove-if-not '(lambda (x) (wcmatch (strcase x) ext))
                            (inpdf:v2l (vla-GetPlotStyleTableNames cfg))))
  (vl-sort l '<)
)

;;; ---------------------------------------------------------------------
;;; Cai dat nguoi dung
;;; ---------------------------------------------------------------------
(defun inpdf:load-settings ()
  (setq *inpdf-mode*  (inpdf:get "mode"  "m1")
        *inpdf-dev*   (inpdf:get "dev"   "DWG To PDF.pc3")
        *inpdf-media* (inpdf:get "media" "ISO_full_bleed_A3_(297.00_x_420.00_MM)")
        *inpdf-ctb*   (inpdf:get "ctb"   "monochrome.ctb")
        *inpdf-rot*   (inpdf:get "rot"   "0")
        *inpdf-order* (inpdf:get "order" "o0")
        *inpdf-click* (inpdf:get "click" "0")
        *inpdf-cover* (inpdf:get "cover" "0")
        *inpdf-merge* (inpdf:get "merge" "1")
        *inpdf-keep*  (inpdf:get "keep"  "0")
        *inpdf-open*  (inpdf:get "open"  "1")
        *inpdf-lang*  (inpdf:get "lang"  "vi")
  )
  (if (/= *inpdf-lastdwg* (strcat (getvar "DWGPREFIX") (getvar "DWGNAME")))
    (setq *inpdf-lastdwg* (strcat (getvar "DWGPREFIX") (getvar "DWGNAME"))
          *inpdf-folder*  (getvar "DWGPREFIX")
          *inpdf-fname*   (strcat (vl-filename-base (getvar "DWGNAME")) ".pdf")
          *inpdf-sample*  nil)
  )
)

(defun inpdf:save-settings ()
  (inpdf:put "mode" *inpdf-mode*)   (inpdf:put "dev" *inpdf-dev*)
  (inpdf:put "media" *inpdf-media*) (inpdf:put "ctb" *inpdf-ctb*)
  (inpdf:put "rot" *inpdf-rot*)     (inpdf:put "order" *inpdf-order*)
  (inpdf:put "click" *inpdf-click*) (inpdf:put "cover" *inpdf-cover*)
  (inpdf:put "merge" *inpdf-merge*) (inpdf:put "keep" *inpdf-keep*)
  (inpdf:put "open" *inpdf-open*)   (inpdf:put "lang" *inpdf-lang*)
)

;;; ---------------------------------------------------------------------
;;; Hop thoai
;;; ---------------------------------------------------------------------
(defun inpdf:find-dcl (/ f)
  (setq f (findfile "INPDF.dcl"))
  (if (null f)
    (progn
      (setq f (inpdf:get "dclpath" nil))
      (if (and f (not (findfile f))) (setq f nil))
    )
  )
  (if (null f)
    (progn
      (alert (inpdf:t 'nodcl))
      (setq f (getfiled "Chon file INPDF.dcl" "INPDF.dcl" "dcl" 0))
      (if f
        (progn
          (inpdf:put "dclpath" f)
          ;; them thu muc vao Support path de lan sau tu tim thay
          (inpdf:add-support (vl-filename-directory f))
        )
      )
    )
  )
  f
)

(defun inpdf:fill (key lst idx)
  (start_list key)
  (mapcar 'add_list lst)
  (end_list)
  (if lst (set_tile key (itoa (if idx idx 0))))
)

(defun inpdf:fill-media (/ i)
  (setq *inpdf-medialist* (inpdf:medias *inpdf-cfg* *inpdf-dev*))
  (setq i (vl-position *inpdf-media* (mapcar 'car *inpdf-medialist*)))
  (if (null i)
    (setq i (vl-position t (mapcar '(lambda (m) (wcmatch (strcase (car m)) "*A3*")) *inpdf-medialist*)))
  )
  (inpdf:fill "media" (mapcar 'cdr *inpdf-medialist*) i)
)

(defun inpdf:update-modes ()
  (mode_tile "keep" (if (= (get_tile "merge") "1") 0 1))
)

(defun inpdf:read-tiles (/ i)
  (setq *inpdf-mode*  (get_tile "mode")
        *inpdf-rot*   (get_tile "rot")
        *inpdf-order* (get_tile "order")
        *inpdf-click* (get_tile "click")
        *inpdf-cover* (get_tile "cover")
        *inpdf-merge* (get_tile "merge")
        *inpdf-keep*  (get_tile "keep")
        *inpdf-open*  (get_tile "open")
        *inpdf-folder* (get_tile "folder")
        *inpdf-fname* (get_tile "fname"))
  (if (and *inpdf-devlist* (/= (get_tile "dev") ""))
    (setq *inpdf-dev* (nth (atoi (get_tile "dev")) *inpdf-devlist*)))
  (if (and *inpdf-medialist* (/= (get_tile "media") ""))
    (setq *inpdf-media* (car (nth (atoi (get_tile "media")) *inpdf-medialist*))))
  (if (and *inpdf-ctblist* (/= (get_tile "ctb") ""))
    (setq *inpdf-ctb* (nth (atoi (get_tile "ctb")) *inpdf-ctblist*)))
)

(defun inpdf:browse (/ sh f p)
  (setq sh (vlax-create-object "Shell.Application"))
  (if sh
    (progn
      (setq f (vl-catch-all-apply 'vlax-invoke-method
                (list sh 'BrowseForFolder 0 (inpdf:t 'browse) 81)))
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
  (if (and p (= (type p) 'STR) (vl-file-directory-p p)) (inpdf:addslash p))
)

(defun inpdf:init-tiles ()
  (set_tile "lang" *inpdf-lang*)
  (set_tile "mode" *inpdf-mode*)
  (if *inpdf-sample* (set_tile "picktxt" (inpdf:sample-text *inpdf-sample*)))
  (inpdf:fill "dev" *inpdf-devlist* (vl-position *inpdf-dev* *inpdf-devlist*))
  (if (not (member *inpdf-dev* *inpdf-devlist*)) (setq *inpdf-dev* (car *inpdf-devlist*)))
  (inpdf:fill-media)
  (inpdf:fill "ctb" *inpdf-ctblist*
              (vl-position (strcase *inpdf-ctb*) (mapcar 'strcase *inpdf-ctblist*)))
  (set_tile "rot" *inpdf-rot*)
  (set_tile "order" *inpdf-order*)
  (foreach k '("click" "cover" "merge" "keep" "open")
    (set_tile k (eval (read (strcat "*inpdf-" k "*"))))
  )
  (set_tile "folder" *inpdf-folder*)
  (set_tile "fname" *inpdf-fname*)
  (inpdf:update-modes)

  (action_tile "dev"
    "(setq *inpdf-dev* (nth (atoi $value) *inpdf-devlist*)) (inpdf:fill-media)")
  (action_tile "merge" "(inpdf:update-modes)")
  (action_tile "browse"
    "(if (setq tmp (inpdf:browse)) (set_tile \"folder\" tmp))")
  (action_tile "lang"
    "(if (/= $value *inpdf-lang*) (progn (inpdf:read-tiles) (setq *inpdf-lang* $value) (inpdf:put \"lang\" *inpdf-lang*) (setq *inpdf-pos* (done_dialog 3))))")
  (action_tile "pick" "(inpdf:read-tiles) (setq *inpdf-pos* (done_dialog 2))")
  (action_tile "accept" "(inpdf:read-tiles) (done_dialog 1)")
  (action_tile "cancel" "(done_dialog 0)")
)

(defun inpdf:pick-sample (/ e)
  (setq e t)
  (while e
    (setq e (entsel (inpdf:t 'c-sample)))
    (cond
      ((null e))
      ((inpdf:frame-ent-p (car e))
       (setq *inpdf-sample* (inpdf:make-sample (car e)))
       (princ (strcat (inpdf:t 'c-sampok) (car *inpdf-sample*) " "
                      (if (= (car *inpdf-sample*) "BLOCK") (cadr *inpdf-sample*) (caddr *inpdf-sample*))))
       (setq e nil))
      (t (princ (inpdf:t 'c-bad)))
    )
  )
)

;;; ---------------------------------------------------------------------
;;; Thu thap khung
;;; ---------------------------------------------------------------------
(defun inpdf:ensure-pspace ()
  (if (and (/= (getvar "CTAB") "Model") (/= (getvar "CVPORT") 1))
    (command "_.PSPACE")
  )
)

(defun inpdf:pick-click (/ e res f)
  (princ (inpdf:t 'c-click))
  (setq e t)
  (while e
    (setq e (entsel (strcat (inpdf:t 'c-clickn) (itoa (1+ (length res))) (inpdf:t 'c-clicke))))
    (cond
      ((null e))
      ((not (inpdf:frame-ent-p (car e)))
       (princ (inpdf:t 'c-bad)))
      ((setq f (inpdf:frame (car e) (getvar "CTAB")))
       (if (vl-member-if '(lambda (x) (inpdf:same-frame-p x f)) res)
         (princ (inpdf:t 'c-dup))
         (progn (redraw (car e) 3) (setq *inpdf-hilite* (cons (car e) *inpdf-hilite*)
                                         res (cons f res))))
      )
    )
  )
  (reverse res)
)

(defun inpdf:collect (/ s ents frs lay bycol)
  (setq bycol (= *inpdf-order* "o1"))
  (cond
    ;; 1. Chon truc tiep
    ((= *inpdf-mode* "m1")
     (inpdf:ensure-pspace)
     (if (= *inpdf-click* "1")
       (setq frs (inpdf:pick-click))
       (progn
         (if (null *inpdf-sample*) (inpdf:pick-sample))
         (if *inpdf-sample*
           (progn
             (princ (inpdf:t 'c-window))
             (setq ents (vl-remove-if-not
                          '(lambda (e) (inpdf:match-p e *inpdf-sample*))
                          (inpdf:ss->list (ssget (inpdf:filter *inpdf-sample*)))))
             (setq frs (inpdf:sort (vl-remove nil (mapcar '(lambda (e) (inpdf:frame e (getvar "CTAB"))) ents)) bycol))
           )
         )
       )
     )
    )
    ;; 2. Toan bo tab hien hanh
    ((= *inpdf-mode* "m2")
     (if (null *inpdf-sample*) (inpdf:pick-sample))
     (if *inpdf-sample*
       (progn
         (setq lay (getvar "CTAB"))
         (setq ents (vl-remove-if-not
                      '(lambda (e) (inpdf:match-p e *inpdf-sample*))
                      (inpdf:ss->list
                        (ssget "_X" (append (inpdf:filter *inpdf-sample*)
                                            (list (cons 410 (inpdf:wcesc lay))))))))
         (setq frs (inpdf:sort (vl-remove nil (mapcar '(lambda (e) (inpdf:frame e lay)) ents)) bycol))
       )
     )
    )
    ;; 3. Tat ca Layout
    ((= *inpdf-mode* "m3")
     (if (null *inpdf-sample*) (inpdf:pick-sample))
     (if *inpdf-sample*
       (foreach lay (inpdf:layouts)
         (setq ents (vl-remove-if-not
                      '(lambda (e) (inpdf:match-p e *inpdf-sample*))
                      (inpdf:ss->list
                        (ssget "_X" (append (inpdf:filter *inpdf-sample*)
                                            (list (cons 410 (inpdf:wcesc lay))))))))
         (setq frs (append frs
                           (inpdf:sort (vl-remove nil (mapcar '(lambda (e) (inpdf:frame e lay)) ents)) bycol)))
       )
     )
    )
  )
  frs
)

(defun inpdf:pick-cover (/ e f)
  (inpdf:ensure-pspace)
  (setq e t)
  (while e
    (setq e (entsel (inpdf:t 'c-cover)))
    (cond
      ((null e))
      ((inpdf:frame-ent-p (car e))
       (setq f (inpdf:frame (car e) (getvar "CTAB")) e nil))
      (t (princ (inpdf:t 'c-bad)))
    )
  )
  f
)

;;; ---------------------------------------------------------------------
;;; Tao Page Setup cho tung khung
;;; ---------------------------------------------------------------------
(defun inpdf:make-setup (name fr / pcs pc model w h pw ph fl pl want)
  (inpdf:del-cfg name)
  (setq pcs   (vla-get-PlotConfigurations *inpdf-doc*)
        model (= (strcase (car fr)) "MODEL")
        pc    (vla-Add pcs name (if model :vlax-true :vlax-false)))
  (vla-put-ConfigName pc *inpdf-dev*)
  (vla-RefreshPlotDeviceInfo pc)
  (vla-put-CanonicalMediaName pc *inpdf-media*)
  (vla-put-PaperUnits pc acMillimeters)
  (vla-SetWindowToPlot pc (inpdf:pt2d (cadr fr)) (inpdf:pt2d (caddr fr)))
  (vla-put-PlotType pc acWindow)
  (vla-put-UseStandardScale pc :vlax-true)
  (vla-put-StandardScale pc acScaleToFit)
  (vla-put-CenterPlot pc :vlax-true)
  (vla-put-PlotWithPlotStyles pc :vlax-true)
  (vl-catch-all-apply 'vla-put-StyleSheet (list pc *inpdf-ctb*))
  (vla-put-PlotWithLineweights pc :vlax-true)
  (vl-catch-all-apply 'vla-put-ScaleLineweights (list pc :vlax-false))
  (if (not model) (vl-catch-all-apply 'vla-put-PlotHidden (list pc :vlax-false)))
  ;; xoay giay
  (vla-GetPaperSize pc 'pw 'ph)
  (setq w (inpdf:fw fr) h (inpdf:fh fr)
        fl (>= w h)
        pl (> pw ph)
        want (cond ((= *inpdf-rot* "1") t) ((= *inpdf-rot* "2") nil) (t fl)))
  (vla-put-PlotRotation pc (if (eq want pl) ac0degrees ac90degrees))
  pc
)

;;; ---------------------------------------------------------------------
;;; Xuat PDF
;;; ---------------------------------------------------------------------
(defun inpdf:write-dsd (dsd sheets outpdf / f dwg i)
  (setq dwg (strcat (getvar "DWGPREFIX") (getvar "DWGNAME")))
  (setq f (inpdf:open-w dsd))
  (foreach l '("[DWF6Version]" "Ver=1" "[DWF6MinorVersion]" "MinorVer=1")
    (write-line l f))
  (setq i 0)
  (foreach s sheets ; s = (setupname layout)
    (setq i (1+ i))
    (write-line (strcat "[DWF6Sheet:Trang_" (inpdf:pad i) "]") f)
    (write-line (strcat "DWG=" dwg) f)
    (write-line (strcat "Layout=" (cadr s)) f)
    (write-line (strcat "Setup=" (car s)) f)
    (write-line (strcat "OriginalSheetPath=" dwg) f)
    (write-line "Has Plot Port=0" f)
    (write-line "Has3DDWF=0" f)
  )
  (foreach l (list
               "[Target]" "Type=6" (strcat "DWF=" outpdf)
               (strcat "OUT=" (vl-filename-directory outpdf) "\\") "PWD="
               "[PdfOptions]" "IncludeHyperlinks=TRUE" "CreateBookmarks=TRUE"
               "CaptureFontsInDrawing=TRUE" "ConvertTextToGeometry=FALSE"
               "VectorResolution=1200" "RasterResolution=400"
               "[AutoCAD Block Data]" "IncludeLayer=FALSE" "PromptForDwfName=FALSE"
               "PromptForPwd=FALSE" "NoOfCopies=1" "ChangedSheetsOnly=FALSE"
               "UseSheetSetProps=FALSE"
               "[SheetSet Properties]" "IsSheetSet=FALSE" "IsHomogeneous=FALSE"
               "SheetSet Name=" "NoOfCopies=1" "PlotStampOn=FALSE" "ViewFile=FALSE"
               "JobID=0" "SelectionSetName=" "AcadProfile=" "CategoryName="
               "LogFilePath=" "IncludeLayer=FALSE" "LineMerge=FALSE"
               "CurrentPrecision=" "PromptForDwfName=FALSE"
               "PwdProtectPublishedDWF=FALSE" "PromptForPwd=FALSE"
               "RepublishingMarkups=FALSE" "PublishSheetSetMetadata=FALSE"
               "PublishSheetMetadata=FALSE" "3DDWFOptions=0 0")
    (write-line l f))
  (close f)
)

(defun inpdf:publish (sheets outpdf / dsd)
  (setq dsd (strcat (inpdf:addslash (getvar "TEMPPREFIX")) "INPDF_job.dsd"))
  (if (findfile dsd) (vl-file-delete dsd))
  (inpdf:write-dsd dsd sheets outpdf)
  (command "_.-PUBLISH" dsd)
  (while (> (getvar "CMDACTIVE") 0) (command ""))
  (findfile outpdf)
)

;; Backup / restore thiet lap layout khi in tung trang bang PlotToFile
(defun inpdf:backup-layout (lay / name bak)
  (setq name (strcat "INPDF_BAK_" (vla-get-Name lay)))
  (if (not (assoc name *inpdf-baks*))
    (progn
      (inpdf:del-cfg name)
      (setq bak (vla-Add (vla-get-PlotConfigurations *inpdf-doc*) name
                         (vla-get-ModelType lay)))
      (vla-CopyFrom bak lay)
      (setq *inpdf-baks* (cons (list name lay bak) *inpdf-baks*))
    )
  )
)

(defun inpdf:restore-layouts ()
  (foreach b *inpdf-baks*
    (vl-catch-all-apply 'vla-CopyFrom (list (cadr b) (caddr b)))
    (vl-catch-all-apply 'vla-Delete (list (caddr b)))
  )
  (setq *inpdf-baks* nil)
)

(defun inpdf:plot-single (pc layname file / lay r)
  (setq lay (vla-Item (vla-get-Layouts *inpdf-doc*) layname))
  (if (/= (strcase (vla-get-Name (vla-get-ActiveLayout *inpdf-doc*))) (strcase layname))
    (vla-put-ActiveLayout *inpdf-doc* lay))
  (inpdf:backup-layout lay)
  (vla-CopyFrom lay pc)
  (if (findfile file) (vl-file-delete file))
  (setq r (vl-catch-all-apply 'vla-PlotToFile (list (vla-get-Plot *inpdf-doc*) file)))
  (and (not (vl-catch-all-error-p r)) (findfile file))
)

(defun inpdf:open-file (f)
  (if f (startapp "explorer.exe" (strcat "\"" f "\"")))
)

;;; ---------------------------------------------------------------------
;;; Chuong trinh in
;;; ---------------------------------------------------------------------
(defun inpdf:run (/ frs cover folder outpdf base sheets n i pc setups ok
                    pagedir pagefile okcount actlay)
  (setq actlay (vla-get-ActiveLayout *inpdf-doc*))
  (setq frs (inpdf:collect))
  (if (= *inpdf-cover* "1")
    (if (setq cover (inpdf:pick-cover))
      (setq frs (cons cover (vl-remove-if '(lambda (x) (inpdf:same-frame-p x cover)) frs)))
    )
  )
  (foreach e *inpdf-hilite* (redraw e 4))
  (setq *inpdf-hilite* nil)

  (cond
    ((null frs) (princ (inpdf:t 'c-none)))
    (t
     (setq folder (inpdf:addslash (vl-string-trim " " *inpdf-folder*)))
     (if (= folder "") (setq folder (getvar "DWGPREFIX")))
     (if (not (inpdf:mkdirs folder))
       (progn (alert (strcat (inpdf:t 'mkdir) folder)) (exit)))
     (setq outpdf (strcat folder (inpdf:pdfname *inpdf-fname*))
           base   (vl-filename-base outpdf)
           n      (length frs))
     (princ (strcat (inpdf:t 'c-found0) (itoa n) (inpdf:t 'c-found)))

     ;; tao page setup
     (setq i 0)
     (foreach f frs
       (setq i (1+ i))
       (setq pc (inpdf:make-setup (strcat "INPDF_P" (inpdf:pad i)) f))
       (setq setups (cons (list (strcat "INPDF_P" (inpdf:pad i)) (car f) pc) setups))
     )
     (setq setups (reverse setups))

     ;; gop PDF bang PUBLISH
     (if (= *inpdf-merge* "1")
       (cond
         ((= (getvar "DWGTITLED") 0)
          (alert (inpdf:t 'unsaved))
         )
         ((and (findfile outpdf) (not (vl-file-delete outpdf)))
          (alert (strcat (inpdf:t 'locked) outpdf (inpdf:t 'locked2)))
         )
         (t
          (princ (strcat (inpdf:t 'c-merging) outpdf))
          (setq ok (inpdf:publish (mapcar '(lambda (s) (list (car s) (cadr s))) setups) outpdf))
          (if (not ok) (princ (inpdf:t 'c-mfail)))
         )
       )
     )

     ;; in tung trang
     (if (or (not ok) (/= *inpdf-merge* "1") (= *inpdf-keep* "1"))
       (progn
         (setq pagedir (if (and ok (= *inpdf-keep* "1"))
                         (strcat folder base "_TungTrang\\")
                         folder))
         (inpdf:mkdirs pagedir)
         (setq i 0 okcount 0)
         (foreach s setups
           (setq i (1+ i))
           (setq pagefile (strcat pagedir base "_" (inpdf:pad i) ".pdf"))
           (princ (strcat (inpdf:t 'c-page) (itoa i) "/" (itoa n) "..."))
           (if (inpdf:plot-single (caddr s) (cadr s) pagefile)
             (setq okcount (1+ okcount)))
         )
         (inpdf:restore-layouts)
         (vl-catch-all-apply 'vla-put-ActiveLayout (list *inpdf-doc* actlay))
       )
     )

     ;; don dep page setup tam
     (foreach s setups (vl-catch-all-apply 'vla-Delete (list (caddr s))))

     ;; ket qua
     (cond
       (ok
        (princ (strcat (inpdf:t 'c-done) (itoa n) (inpdf:t 'c-pages) outpdf))
        (if (= *inpdf-open* "1") (inpdf:open-file outpdf)))
       (okcount
        (princ (strcat (inpdf:t 'c-done) (itoa okcount) "/" (itoa n) (inpdf:t 'c-pages) pagedir))
        (if (and (= *inpdf-open* "1") (> okcount 0)) (inpdf:open-file pagedir)))
     )
    )
  )
)

;;; ---------------------------------------------------------------------
;;; Lenh chinh
;;; ---------------------------------------------------------------------
(defun c:INPDF (/ dcl id what olderr oldvars tmp)
  (setq *inpdf-doc* (vla-get-ActiveDocument (vlax-get-acad-object))
        *inpdf-pos* nil)
  (setq oldvars (mapcar '(lambda (v) (cons v (getvar v)))
                        '("CMDECHO" "BACKGROUNDPLOT" "FILEDIA" "EXPERT")))
  (setq olderr *error*)
  (defun *error* (msg)
    (if (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*"))
      (princ (strcat (inpdf:t 'c-err) msg)))
    (foreach e *inpdf-hilite* (redraw e 4))
    (setq *inpdf-hilite* nil)
    (inpdf:restore-layouts)
    (inpdf:del-cfg "INPDF_TMP")
    (foreach v oldvars (vl-catch-all-apply 'setvar (list (car v) (cdr v))))
    (vla-EndUndoMark *inpdf-doc*)
    (setq *error* olderr)
    (princ)
  )
  (vla-StartUndoMark *inpdf-doc*)
  (setvar "CMDECHO" 0)

  (inpdf:load-settings)
  (setq *inpdf-cfg*      (inpdf:tmpcfg)
        *inpdf-devlist*  (inpdf:devices *inpdf-cfg*)
        *inpdf-ctblist*  (inpdf:ctbs *inpdf-cfg*))

  (if (and (setq dcl (inpdf:find-dcl)) (> (setq id (load_dialog dcl)) 0))
    (progn
      (setq what 2)
      (while (>= what 2)
        (if (not (if *inpdf-pos*
                   (new_dialog (if (= *inpdf-lang* "en") "inpdf_en" "inpdf_vi") id "" *inpdf-pos*)
                   (new_dialog (if (= *inpdf-lang* "en") "inpdf_en" "inpdf_vi") id)))
          (progn (alert (inpdf:t 'dclerr)) (exit)))
        (inpdf:init-tiles)
        (setq what (start_dialog))
        (if (= what 2) (inpdf:pick-sample))
      )
      (unload_dialog id)
      (inpdf:del-cfg "INPDF_TMP")
      (if (= what 1)
        (progn
          (inpdf:save-settings)
          (setvar "BACKGROUNDPLOT" 0)
          (setvar "FILEDIA" 0)
          (inpdf:run)
        )
      )
    )
  )
  (foreach v oldvars (vl-catch-all-apply 'setvar (list (car v) (cdr v))))
  (vla-EndUndoMark *inpdf-doc*)
  (setq *error* olderr)
  (princ)
)

;; Thu muc font SHX do INSTALL_FONT.cmd ghi lai -> them vao Support path
(inpdf:add-support (inpdf:get "fontdir_shx" nil))
(princ "\nINPDF da nap / loaded. Go lenh / Type: INPDF")
(princ)
