;;; ============================================================================
;;; DEMO GRATUITE - BOITE A OUTILS AUTOCAD BTP (DWG PRO)
;;; Commandes incluses : NETTOYAGE | CALBTP
;;; Pack complet (10 routines + Manuel 54p + Gabarit .DWT + .CTB + Blocs) :
;;; https://dwgpro.gumroad.com/l/pack-pro-autocad-btp
;;; ============================================================================

;;; 1. NETTOYAGE : Purge totale (RegApps, donnees DGN, blocs/calques, echelles) + Audit
(defun c:NETTOYAGE ( / *error* old_cmd vers)
  (defun *error* (msg)
    (if old_cmd (setvar "CMDECHO" old_cmd))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\n[NETTOYAGE] Erreur : " msg))
    )
    (princ)
  )

  (setq old_cmd (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)
  (setq vers (atof (getvar "ACADVER")))

  (princ "\n[NETTOYAGE] Nettoyage complet en cours, veuillez patienter...")
  (command "_.AUDIT" "_Y")
  (command "_.-PURGE" "_R" "*" "_N")
  (if (>= vers 20.0)
    (command "_.-PURGE" "_O")
  )
  (command "_.-PURGE" "_A" "*" "_N")
  (command "_.-PURGE" "_A" "*" "_N")
  (command "_.-SCALELISTEDIT" "_R" "_Y" "_E")
  (command "_.AUDIT" "_Y")

  (setvar "CMDECHO" old_cmd)
  (princ "\n[NETTOYAGE] Termine : fichier audite, purge (RegApps/DGN inclus) et echelles reinitialisees.")
  (princ)
)

;;; 2. CALBTP : Cree automatiquement les 15 calques BTP standardises
(defun c:CALBTP (/ lin_file creer-calque)
  (setq lin_file (findfile "acadiso.lin"))
  (if lin_file
    (progn
      (if (not (tblsearch "LTYPE" "ACAD_ISO02W100"))
        (command "_.-LINETYPE" "_Load" "ACAD_ISO02W100" lin_file "")
      )
      (if (not (tblsearch "LTYPE" "ACAD_ISO04W100"))
        (command "_.-LINETYPE" "_Load" "ACAD_ISO04W100" lin_file "")
      )
    )
  )

  (defun creer-calque (nom coul ep_100 tlin plot_flag / lt_name)
    (setq lt_name (if (tblsearch "LTYPE" tlin) tlin "Continuous"))
    (if (not (tblsearch "LAYER" nom))
      (entmake
        (list
          '(0 . "LAYER")
          '(100 . "AcDbSymbolTableRecord")
          '(100 . "AcDbLayerTableRecord")
          (cons 2 nom)
          '(70 . 0)
          (cons 62 coul)
          (cons 6 lt_name)
          (cons 290 plot_flag)
          (cons 370 ep_100)
        )
      )
    )
  )

  (creer-calque "00-XREF-ARCHI"     252  9 "Continuous"     1)
  (creer-calque "00-FENETRE-VP"       6  5 "Continuous"     0)
  (creer-calque "01-GROS-OEUVRE"      7 50 "Continuous"     1)
  (creer-calque "01-VOILES-BETON"     4 40 "Continuous"     1)
  (creer-calque "01-FONDATIONS"       3 35 "ACAD_ISO02W100" 1)
  (creer-calque "02-SECOND-OEUVRE"    2 25 "Continuous"     1)
  (creer-calque "02-MENUISERIES"      5 18 "Continuous"     1)
  (creer-calque "02-MOBILIER"         9 13 "Continuous"     1)
  (creer-calque "03-AXES-TRAMES"      1 13 "ACAD_ISO04W100" 1)
  (creer-calque "03-HACHURES"         8  9 "Continuous"     1)
  (creer-calque "04-COTATIONS"        3 15 "Continuous"     1)
  (creer-calque "04-TEXTES-ANNOT"     7 18 "Continuous"     1)
  (creer-calque "05-RESEAUX-VRD"     10 30 "ACAD_ISO02W100" 1)
  (creer-calque "05-SECURITE-PMR"    10 25 "Continuous"     1)
  (creer-calque "06-CARTOUCHE"        7 25 "Continuous"     1)

  (princ "\n[CALBTP] 15 calques BTP normalises crees avec succes.")
  (princ)
)

(princ "\n>> Demo DWG PRO chargee : tapez NETTOYAGE ou CALBTP <<")
(princ)
