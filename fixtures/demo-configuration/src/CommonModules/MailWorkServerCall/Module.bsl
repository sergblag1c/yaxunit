// Function checks the mailbox for new mail
//
// Returns:
//  Number - number of new mails
Function CheckMail() Export
	IMAPMailbox = SessionParameters.IMAPMailbox;
	If IMAPMailbox = "" Then
	    IMAPMailbox = "INBOX";
	EndIf;
    Return MailWork.CheckMails(Constants.UseIMAP.Get(), IMAPMailbox);
EndFunction

// Function gets the mails
//
// Parameters:
//  Count - Number - number of received mails
//  UseIMAP - Boolean - the flag of using IMAP
//  IMAPMailbox - String - the mailbox to get the mails from
//
// Returns:
//  Boolean - True if the mails were received
Function GetMails(Count, UseIMAP, IMAPMailbox) Export
	Return MailWork.GetMails(Count, UseIMAP, IMAPMailbox);
EndFunction
