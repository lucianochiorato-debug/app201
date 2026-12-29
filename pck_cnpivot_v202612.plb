create or replace package body pck_cnpivot  
is  
  
function nro (p_lista varchar2)  
return t_nro pipelined  
is  
  
v_lista varchar2(32740);  
r r_nro;  
  
n_ini  number;  
n_fin  number;  
n_tam  number;  
  
begin  
  
 if SUBSTR(p_lista,1,1) <> ':' THEN  
     v_lista := ':'||p_lista||':';  
 ELSE  
     v_lista := p_lista;  
 end if;  
  
  -- recupera lisa  
  for i in 1..32740 loop  
  
    exit when substr(v_lista,i,1) IS NULL;  
  
    if substr(v_lista,i,1) = ':' and n_ini is null then  
      n_ini := i;  
    elsif substr(v_lista,i,1) = ':' and n_fin is null  then  
      n_fin := i;  
      n_tam := (n_fin - n_ini) - 1;  
      n_ini := n_ini + 1;  
      r.nro := substr(v_lista,n_ini,n_tam);  
      n_ini := n_fin;  
      n_fin := null;  
  
      pipe row(r);  
  
    end if;  
  
  end loop;  
  
  
  return;  
  
end nro;  
  
function str (p_lista varchar2)  
return t_str pipelined  
is  
  
v_lista varchar2(32740);  
r r_str;  
  
n_ini  number;  
n_fin  number;  
n_tam  number;  
  
begin  
  
 if SUBSTR(p_lista,1,1) <> ':' THEN  
     v_lista := ':'||p_lista||':';  
 ELSE  
     v_lista := p_lista;  
 end if;  
  
  -- recupera lisa  
  for i in 1..32740 loop  
  
    exit when substr(v_lista,i,1) IS NULL;  
  
    if substr(v_lista,i,1) = ':' and n_ini is null then  
      n_ini := i;  
    elsif substr(v_lista,i,1) = ':' and n_fin is null  then  
      n_fin := i;  
      n_tam := (n_fin - n_ini) - 1;  
      n_ini := n_ini + 1;  
      r.str := substr(v_lista,n_ini,n_tam);  
      n_ini := n_fin;  
      n_fin := null;  
  
      pipe row(r);  
  
    end if;  
  
  end loop;  
  
  
  return;  
  
end str;  
  
function qtd (p_lista varchar2)  
  return number  
  is  
  
  n_qtd number;  
  
begin  
  
  select count(1) into n_qtd from (table(pck_cnpivot.str(p_lista))) v;  
  
  return(nvl(n_qtd,0));  
  
end qtd;  
  
function get_tag (p_lista varchar2, p_nro number)  
  return varchar2  
  is  
  
  v_str   varchar2(32478);  
  
begin  
  
select v.str into v_str from  
(  
SELECT v.str, rownum nro from (table(pck_cnpivot.str(p_lista))) v  
) v  
where v.nro = p_nro;  
  
  return(v_str);  
  
exception  
   when no_data_found then  
       return(' ');  
end get_tag;  
  
  
function get_tag_agreg (p_lista varchar2, p_nro number)  
  return varchar2  
  is  
  
  v_str   varchar2(32478);  
  
begin  
  
for r1 in (  
select v.str, v.nro  from  
(  
SELECT v.str, rownum nro from (table(pck_cnpivot.str(p_lista))) v  
) v  
where v.nro <= p_nro) loop  
  
   if r1.nro = 1 then  
      v_str :=  r1.str;  
   else  
      v_str := v_str||':'||r1.str;  
   end if;  
  
end loop;  
  
  return(v_str);  
  
exception  
   when no_data_found then  
       return(' ');  
end get_tag_agreg;  
 
 
  
end pck_cnpivot;
/