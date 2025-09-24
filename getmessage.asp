<%@ Language=VBScript %>
<%response.charset="utf-8"%>
<!--#include file="inc/conn.asp"-->
<!--#include file="inc/pages.asp"-->
<%
if trim(request.form("rnd"))="" then
    response.write "非法提交!"
    response.end
end if
%>

<%
if trim(session("intime"))="" then session("intime")=DTS(now())
sql="select Top 30 * from [Msg] order by [ID] DESC"
if howToShowMsg then sql="select Top 30 * from [Msg] where ([MsgDate] -" & session("intime") & " >0) order by [ID] DESC"
set rs=server.createobject("adodb.recordset")
rs.open sql,conn,1,1
if rs.eof and rs.bof then
	response.write ""
else
    dim k:k=0
    dim str:str=""
    dim dels:dels=""
	do while not rs.eof
	    k=k+1
		str= "<br><span class=""xiao"">" & dt(rs("MsgDate")) & " " & dels & "</span></div>" & str
		if rs("MsgFace")<>"" then
			 str= "<img src=""" & rs("MsgFace") & """ />" & str
		end if
		content=rs("MsgContent")
		
		content=replace(replace(content,"<","&lt;"),">","&gt;")
		
		str="<span style='color:" & rs("MsgColor") & "'>" & content & "</span>" & str
		
		fstr="<b>" & rs("FromUser") & "</b>"
		tstr="<b style=""color:#6fb4e6;"">" & rs("ToUser") & "</b>"
		if (isOnline(rs("FromUser")) and session("User")<>rs("FromUser")) or rs("FromUser")="所有人" then
		    fstr="<a href=""#"" onclick=""setTo('" & rs("FromUser") & "');"">" & rs("FromUser") & "</a>"
		end if
		if (isOnline(rs("ToUser")) and session("User")<>rs("ToUser")) or rs("ToUser")="所有人" then
		    tstr="<a href=""#"" onclick=""setTo('" & rs("ToUser") & "');"">" & rs("ToUser") & "</a>"
		end if
		if session("admin")<>"" then
		    dels="<a href=""#"" onclick=""delMsg(" & rs("ID") & ");"">删除信息</a>"
		end if		
		str="" & fstr & "<span> @ </span>" & tstr & "<br />" & str 
		if k mod 2=0 then
		str="<br><div class=""nr"">" & str
		else
		str="<br><div class=""nr"">" & str		
		end if
		rs.movenext
	loop
end if
rs.close
set rs=nothing
conn.close
set conn=nothing
response.write str
%>