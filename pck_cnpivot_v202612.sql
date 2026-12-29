create or replace package pck_cnpivot  
is  
  
type r_nro is record (nro           number);  
  
type t_nro is table of r_nro;  
  
type r_str is record (str           varchar2(240));  
  
type t_str is table of r_str;  
  
  
function nro (p_lista varchar2)  
return t_nro pipelined;  
  
function str (p_lista varchar2)  
return t_str pipelined;  
  
function qtd (p_lista varchar2)  
  return number;  
  
function get_tag (p_lista varchar2, p_nro number)  
  return varchar2;  
  
function get_tag_agreg (p_lista varchar2, p_nro number)  
  return varchar2;  
  
end pck_cnpivot;
/