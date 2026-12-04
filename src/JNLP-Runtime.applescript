-- JNLP Runtime
--
-- .jnlp dosyalarını Java Web Start ile, ev dizini yerine /tmp altındaki
-- boş bir klasörden başlatır.
--
-- Neden: çift tıklamada Java Web Start uygulamayı ev dizininde çalıştırır.
-- Dosya ya da kütüphaneleri önce çalışma dizininde arayan uygulamalar, ev
-- dizinindeki aynı adlı bir dosya ya da klasörle karşılaşıp yanlış girişi
-- kullanmaya çalışabilir. Boş bir çalışma dizini bu çakışmayı ortadan kaldırır.

property javawsPath : "/usr/bin/javaws"

on launchJNLP(jnlpPath)
	-- Her başlatma için /tmp altında yeni, boş bir çalışma dizini açılır.
	set cmd to "d=$(/usr/bin/mktemp -d /tmp/jnlp-runtime.XXXXXX) && cd \"$d\" && " & ¬
		quoted form of javawsPath & " " & quoted form of jnlpPath & " >/dev/null 2>&1 &"
	do shell script cmd
end launchJNLP

on open theItems
	repeat with anItem in theItems
		set p to POSIX path of anItem
		if p ends with ".jnlp" then
			try
				launchJNLP(p)
			on error errMsg
				display alert "JNLP Runtime" message "Dosya başlatılamadı:" & return & p & return & return & errMsg as critical
			end try
		else
			display alert "JNLP Runtime" message "Bu dosya bir .jnlp dosyası değil:" & return & p
		end if
	end repeat
end open

on run
	display dialog "JNLP Runtime, .jnlp dosyalarını ev dizini dışından başlatır." & return & return & ¬
		"Kullanmak için bir .jnlp dosyasına çift tıklayın ya da dosyayı bu uygulamanın üzerine bırakın." buttons {"Tamam"} default button 1 with title "JNLP Runtime"
end run
