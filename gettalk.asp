<%@ Language=VBScript %>
<%response.CharSet="utf-8" %>
<!--#include file="inc/conn.asp"-->
<!--#include file="inc/pages.asp"-->
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<title>消息记录</title>
<style>
BODY {font-size:12px;font-family:'Arial,宋体';margin:10px;}
.nr{line-height:150%;padding:3px;}
.hs{color:gray;margin-right:5px;float:right;}
IMG{border:0px;vertical-align:text-bottom;}
</style>
</head>
<body>
<font color="red">72小时消息记录</font><br />
<%
page=cint(request.querystring("page"))
if page="" or page<1 then page=1
s_url="gettalk.asp?"
sql="select * from [Msg] order by [ID] DESC"
set rs=server.createobject("adodb.recordset")
rs.open sql,conn,1,1
if rs.eof and rs.bof then
	response.write "记录已清空或没有信息"
else
    	dim k:k=0
	rs.pagesize=100
	if page>rs.pagecount then page=rs.pagecount
	rs.AbsolutePage=cint(page)
	str=str & getpages(rs.recordcount,cint(page),rs.pagecount,s_url)
	do while not rs.eof and k<rs.pagesize
	    k=k+1
		str=str & "<div class=""nr"">"
		fstr="" & rs("FromUser") & ""
		tstr="" & rs("ToUser") & ""		
		str=str & "" & fstr & " @ " & tstr & ":<font class=""hs"">" & DT(rs("MsgDate")) & "</font>"
		content=rs("MsgContent")
		content=replace(replace(replace(content,"&","&amp;"),"<","&lt;"),">","&gt;")
		
		str=str & "" & content & ""
		if rs("MsgFace")<>"" then
			 str=str & "<img src=""" & rs("MsgFace") & """/>"
		end if
                str=str & "</div>"
		rs.movenext
	loop
	str=str & getpages(rs.recordcount,cint(page),rs.pagecount,s_url)
end if
rs.close
set rs=nothing
conn.close
set conn=nothing
response.write str
%>
</body>
</html>