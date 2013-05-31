;; Emacs-Lisp code to help with editing the LensKit wiki

(defvar lenskit-javadoc-base
  "http://lenskit.grouplens.org/apidocs/"
  "Base URL for LensKit API documentation")

(defun lenskit-insert-javadoc-class-reference (class)
  "Insert a reference to a class LensKit's JavaDoc"
  (interactive "MReference class: ")
  (let* ((parts (split-string class "\\."))
	 (name (car (last parts)))
	 (url (concat lenskit-javadoc-base
		      (mapconcat 'identity parts "/")
		      ".html")))
    (save-excursion
      (backward-paragraph)
      (unless (save-excursion
		(forward-line -1)
		(looking-at "\\[.*\\]:"))
	(insert "\n"))
      (insert (format "[%s]: %s\n" name url)))
    (insert (format "[`%s`][]" name))))
