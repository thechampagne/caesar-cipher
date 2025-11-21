(defn encrypt [text key]
  (def encrypted @"")
  (var i 0)
  (each c text
    (do
      (if (and (>= c 65) (<= c 90))
	(do
	  (def start 65)
	  (put encrypted i (+ (mod (+ (- c start) key) 26) start)))
	(if (and (>= c 97) (<= c 122))
	  (do
	    (def start 97)
	    (put encrypted i (+ (mod (+ (- c start) key) 26) start)))
	  (put encrypted i c)))   
      (++ i)))
  encrypted)

(defn report-error [msg]
  (file/write stderr msg)
  (os/exit 1))

(defn main [& args]
  (try
    (do
      (def len (length args))
      (when (<= len 1) (report-error "Error: expected encrypt or decrypt command\n"))
      (if (= (args 1) "encrypt")
	(do
	  (when
	      (<= len 2) (report-error "Error: expected key for encryption\n"))
	  (when
	      (<= len 3) (report-error "Error: expected file to encrypt\n"))
	  (def f (file/open (args 3) :r))
	  (when (= f nil)
	    (report-error (string "Error: something went wrong reading '" (args 3) "'\n")))
	  (def encrypted (encrypt (file/read f :all) (int/to-number (int/s64 (args 2)))))
	  (file/close f)
	  (def f (file/open (string (args 3) ".cce") :w))
	  (when (= f nil)
	    (report-error (string "Error: something went wrong writing '" (args 3) "'.cce\n")))
	  (file/write f encrypted)
	  (file/close f))
	(if (= (args 1) "decrypt")
	  (do
	    (when
		(<= len 2) (report-error "Error: expected key for decryption\n"))
	    (when
		(<= len 3) (report-error "Error: expected file to decrypt\n"))
	    (def f (file/open (args 3) :r))
	    (when (= f nil)
	      (report-error (string "Error: something went wrong reading '" (args 3) "'\n")))
	    (def encrypted (encrypt (file/read f :all) (- (int/to-number (int/s64 (args 2))))))
	    (file/close f)
	    (def f (file/open (string (args 3) ".ccd") :w))
	    (when (= f nil)
	      (report-error (string "Error: something went wrong writing '" (args 3) "'.ccd\n")))
	    (file/write f encrypted)
	    (file/close f))
	  (report-error (string "Error: wrong command '" (args 1) "'\n")))))
    ([err]
     (report-error (string "Error: " err "\n")))))
