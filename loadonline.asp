<%@ Language=VBScript %>
<%response.charset="utf-8"%>
<!--#include file="inc/conn.asp"-->
<%
if trim(request.form("rnd"))="" then
    response.write "非法提交!"
    response.end
end if
dim ty:ty=request.form("type")
if ty="checkonline" then
    if not isOnline(session("user")) then session("user")=""
    response.Write session("user")
elseif ty="showonline" then
    conn.execute "delete from [Msg] where (" & DTS(now()) & " - [MsgDate] > " & (msgExpires * 60) & ")"
    sql="select * from [online] order by [ID] DESC"
    set rs=server.CreateObject("Adodb.recordset")
    rs.Open sql,conn,1,1
    if rs.EOF and rs.BOF then
        response.Write "点击登录"
    else
        str=""
        do while not rs.EOF 
            fstr=""
            onlinetime=DTS(now())-rs("LoginTime")
            lefttime=DTS(now())-rs("LastTime")
            fstr=rs("User")
		    if isOnline(rs("User")) and session("User")<>rs("User") then
		        fstr="<span><img src=""img/user.png""><a href=""#"" onclick=""setTo('" & rs("User") & "');"">" & rs("User") & "</a></span>"
	    	end if
	    	gstr=""
	    	if session("admin")<>"" then
            gstr="<span><a href=""#"" onclick=""kickUserSingle('" & rs("User") & "');"">踢出</a></span>"
            end if           
            'str=str & fstr & "  <span style=""color:gray;"">" & onlinetime & "/" & lefttime & "</span> " & gstr & "<br />"
			str=str & fstr
            rs.MoveNext 
        loop
        response.Write str
    end if
    rs.Close
    set rs=nothing
end if
conn.close
set conn=nothing
%>
