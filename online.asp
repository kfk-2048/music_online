<%@ Language=VBScript %>
<%response.charset="utf-8"%>
<!--#include file="inc/conn.asp"-->
<%
if trim(request.form("rnd"))="" then
    response.write "非法提交!"
    response.end
end if
dim ty:ty=request.Form("type")
dim target
if ty="kickmuti" then
    nTime=DTS(now())
    conn.execute "delete from [online] where (" & nTime & "-[LastTime] >= " & (userExpires * 60) & ")"  '系统自动踢人
elseif ty="kicksingle" then '管理员踢人
    if session("admin")<>""then
        target=request.Form("username")
        if isOnline(target) then
            conn.execute "delete from [online] where [User]='" & target & "'"
        end if
        response.Write "yes"
    else
        response.Write "noadmin"
    end if
elseif ty="delmsg" then
    if session("admin")<>"" then
        target=request.Form("id")
        conn.execute "delete from [Msg] where [ID]=" & target
        response.Write "yes"
    else
        response.Write "noadmin"
    end if
end if
conn.close
set conn=nothing
%>