<%@ Language=VBScript %>
<%response.charset="utf-8"%>
<!--#include file="inc/conn.asp"-->
<%
lastM=clng(session("old"))
nowM=clng(timer)
if nowM-lastM>=3 then
	session("old")=nowM
	if trim(request.form("rnd"))="" then
    		response.write "非法提交!"
    		response.end
	end if
	if session("user")<>"" then
		set rs=server.createobject("adodb.recordset")
		rs.open "select * from [Msg]",conn,1,3
		rs.addnew()
		rs("FromUser")=session("user")
		rs("ToUser")=request.form("towho")
		rs("MsgColor")=request.form("fcolor")
		rs("MsgFace")=request.form("fface")
		' 对MsgContent字段进行HTML转义处理
		rs("MsgContent")=Server.HTMLEncode(request.form("tomsg"))
		rs("MsgDate")=DTS(now())
		rs("MsgIP")=request.servervariables("REMOTE_ADDR")
		rs.update()
		rs.close
		set rs=nothing
		conn.execute "update [online] set [LastTime]=" & DTS(now()) & "  where [User]='" & session("user") & "'"
	else
		response.write "err"
	end if
else
	response.write "fast"
end if
conn.close
set conn=nothing
%>