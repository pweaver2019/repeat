$!
$!      REPEAT.COM
$!
$!         Command procedure to let you repeat a DCL command
$!         through a Directory.
$!
$!      EXAMPLES:
$!         REPEAT DIFFERENCES *.RMS; [-.DEV]        !Compares each RMS with the
$!                                                  !same RMS in [-.DEV] 
$!         DIRECTORY/NOHEAD/NOTRAIL/OUT=RMS.LST *.RMS;
$!         REPEAT DIFFERENCES @RMS.LST [-.DEV]      !Uses the files listed in
$!                                                  !RMS.LST 
$!         REPEAT "SET FILE/OWNER=PARENT" @UIC.LST  !If you want spaces in the
$!                                                  !command, enclose in quotes
$!
$TOP:
$ ON ERROR THEN GOTO ERROR_HANDLER
$ ON CONTROL_Y THEN GOTO ERROR_HANDLER
$!
$ IF "''F$TYPE(ESC)'" .EQS. "" THEN ESC[0,7] = 27
$!
$ L_FILE := ""
$ SCR_CMP := "N"
$ IF "''P1'" .EQS. "" THEN INQUIRE/NOPUNC P1 "Command: "
$!
$ FIRST_THREE := "''F$EXTRACT(0,3,P1)'"
$ IF FIRST_THREE .EQS. "SCR" .OR. FIRST_THREE .EQS. "CMP" -
   .OR. FIRST_THREE .EQS. "REP" .OR. FIRST_THREE .EQS. "COM" THEN -
      SCR_CMP := "Y"
$!
$ IF "''P1'" .NES. "" .AND. "''P2'" .NES. "" THEN GOTO CHKP2
$!
$ IF "''P2'" .EQS. "" THEN INQUIRE/NOPUNC P2 "File: "
$ IF "''P3'" .EQS. "" THEN INQUIRE/NOPUNC P3 "Trailing Command: "
$!
$CHKP2:
$!
$!         Check to see if we have a directory listing passed to us.
$!
$ INDIRECT := "N"
$ IF "''F$EXTRACT(0,1,P2)'" .EQS. "@" THEN INDIRECT := "Y"
$ IF INDIRECT THEN P2 := 'F$EXTRACT(1,255,P2)' 
$!
$ SET MESSAGE/NOFACILITY/NOIDENTIFICATION/NOSEVERITY/NOTEXT
$ CLOSE IN_FIL
$ SET MESSAGE/FACILITY/IDENTIFICATION/SEVERITY/TEXT
$ IF INDIRECT THEN OPEN/READ IN_FIL 'P2' /ERROR=ERROR_HANDLER
$!
$LOOP:
$ IF INDIRECT THEN READ IN_FIL FILE_NAME /END=DONE/ERROR=ERROR_HANDLER
$ IF .NOT. INDIRECT THEN FILE_NAME = "''F$SEARCH(P2,)'"
$ IF FILE_NAME .EQS. "" THEN GOTO DONE
$ IF FILE_NAME .EQS. L_FILE THEN GOTO DONE
$!
$ IF SCR_CMP THEN FILE_NAME := "''F$PARSE(FILE_NAME,,,"NAME")'"
$!
$ WRITE SYS$OUTPUT "''ESC'[1m''P1' ''FILE_NAME' ''P3' ''P4' ''P5' ''P6' ''P7' ''P8' ''ESC'[0m"
$ ASSIGN/USER_MODE SYS$COMMAND: SYS$INPUT
$ 'P1 'FILE_NAME 'P3 'P4 'P5 'P6 'P7 'P8
$ GOTO LOOP
$!
$ERROR_HANDLER:
$ 
$ INQUIRE/NOPUNC ANS "Do you want to continue with the loop? (Y/N) "
$!
$ ON ERROR THEN GOTO ERROR_HANDLER
$ ON CONTROL_Y THEN GOTO ERROR_HANDLER
$!
$ IF ANS .NE. "N" THEN GOTO LOOP
$!
$DONE:
$ SET MESSAGE/NOFACILITY/NOIDENTIFICATION/NOSEVERITY/NOTEXT
$ CLOSE IN_FIL
$ SET MESSAGE/FACILITY/IDENTIFICATION/SEVERITY/TEXT
$ EXIT
$!
