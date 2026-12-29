create or replace procedure prc_cubo_emp (p_lin         varchar2 
                                        ,p_col         varchar2    
                                        ,p_col_sum     varchar2 default null    
                                        ,p_sum         varchar2 default 'SUM'    
                                        ,p_tip_calculo varchar2 default 'SOMA_VENDA'    
                                       ,p_ordem       varchar2 default 'TOTAL'  ) is    
    
  -- Controle colspam rowspam    
  type rlc is record    
    (vl varchar2(1000));    
        
  type tc is table of rlc index by varchar2(448);    
  type tl is table of tc  index by varchar2(448);    
  type tc1 is table of rlc index by binary_integer;      
  type tv is table of tc1  index by varchar2(448);    
  type trc is table of tc     index by varchar2(448);    
  type tlin is table of number index by varchar2(1000);    
      
      
    
   -- Controle rowspan e colspan new    
  --Colspan    
   qcx      trc; -- Quatidade de Valores    
   nqcx     varchar2(1000);    
   vqcx     varchar2(1000);    
   qci      number := 1;    
   qcxt     tc;    
   qcy      trc; -- Quantidde de colunas totais    
   -- fim colspan    
       
  --rowspan    
   qlx      trc; -- Quatidade de Valores    
   nqlx     varchar2(1000);    
   vqlx     varchar2(1000);    
   qli      number := 1;    
   qlxt     tc;    
   qly      trc; -- Quantidde de colunas totais    
   tel      tlin;    
  --fim rowspan    
       
    
  --    
       
    
   v_tipo_resumo varchar2(255) := upper(p_tip_calculo) ;    
   v_ordem       varchar2(255) := upper(p_ordem) ;    
    
   v_pos varchar2(10000);    
   v_nome varchar2(100);    
    
   v_lc_tipo_agrupamento VARCHAR2(102);    
    
     --    
     type ro_reg IS RECORD    
     (linha         varchar2(32000),    
      ind           varchar2(1000),    
      vl_ordem      number);    
    
     type tabela_o  is table of ro_reg index by binary_integer;    
     type tabela_od is table of ro_reg index by varchar2(1204);    
    
     io      number := 0;    
     v_colo  varchar2(1204);    
     tabo    tabela_o;    
     tabod   tabela_od;    
   --    
    
    
   v_formato VARCHAR2(30) := '999G999G990D00';    
   n_lin     number := 0;    
   n_col     number := 0;    
    
   type tab_coluna is table of number index by varchar2(1000);    
   type tab_linha  is table of number index by varchar2(1000);    
    
   col   tab_coluna;    
   lin   tab_linha;    
   colq    tab_coluna;    
   linq    tab_linha;    
   v_indq  varchar2(1000);    
    
   tamc  tab_coluna;    
    
   lxc    tab_linha;    
   lxcq   tab_linha;    
   lxct   tab_linha;    
    
    
   lxc1    tab_linha;    
   lxc2    tab_linha;    
    
    
   v_col_tag varchar2(32004);    
   v_lin_tag varchar2(32004);    
   v_col     varchar2(1000);    
   v_lin     varchar2(1000);    
    
   i           number := 0;    
   n           number := 0;    
   il          number := 0;    
   n_taml      number := 0;    
   n_tamc      number := 0;    
   v_ind       varchar2(1000);    
   v_indc      varchar2(1000);    
   v_linha     clob;    
    
   l_tot       number;    
   c_tot       number;    
    
    
 
    
cursor c1 is    
SELECT e.Empno,     
       e.Ename,  
       e.Job   , 
       e.Mgr    , 
       to_char(e.Hiredate,'yyyy') ano , 
       to_char(e.Hiredate,'yyyy-mm Month') mes , 
       to_char(e.Hiredate,'mm') bimestre , 
       e.Sal      , 
       e.Comm     , 
       d.Deptno  depto, 
       d.Dname   , 
       d.Loc     , 
       'teste' tipo, 
       'historico' historico, 
       'quadrimestre' quadrimestre, 
       'semestre' semestre, 
       'trimestre' trimestre, 
       e.sal vl_realizado,  
       nvl(g.ename,'.') gerente 
  FROM Emp e, Dept d, emp g    
 WHERE d.Deptno = e.Deptno 
   and g.empno (+) = e.mgr;    
    
    
begin    
    

    
v_pos := ' 1 ';    
htp.p('<style>    
    
.tab {    
    border: 1px solid #CDCDCD;    
    border-collapse: collapse;    
    border-spacing: 0;    
    font-family: Tahoma;    
}    
    
.cab {    
    font-size: 8pt;    
    vertical-align: center;    
    text-align: start;    
    background-color: #e6EEEE;    
    border: 1px solid #CDCDCD;    
    min-width: 30px;    
    padding: 4px;    
}    
    
.lin {    
    font-size: 8pt;    
    vertical-align: center;    
    text-align: start;    
    background-color: #e6EEEE;    
    border: 1px solid #CDCDCD;    
    padding: 4px;    
}    
    
.cel {    
    font-size: 8pt;    
    text-align: end;    
    vertical-align: center;    
    background-color: white;    
    border: 1px solid #CDCDCD;    
    padding: 4px;    
}    
    
.sep {    
    background-color: lightgray;    
    height: 8px;    
    min-height: 8px;    
    max-height: 8px;    
    width: 1px;    
    min-width: 1px;    
    max-width: 1px;    
}    
    
.vaz {    
    background-color: aliceblue;    
}    
    
.neg {    
    font-weight: bold;    
}    
    
.cen {    
    text-align: center;    
}    
    
    
.tot {    
    text-align: end;    
}    
    
</style>    
    
<table id="tabela" class="tab">    
      <tbody>');    
    
    
  -- Tunning    
  v_lc_tipo_agrupamento := 'ANO';    
        
  
    
  --    
    
  v_col_tag := p_col ; --:P4204_COLUNA;    
  v_lin_tag := p_lin ; --:P4204_LINHA2;    
    
  if v_col_tag is null and v_lin_tag is null then    
    n := 1;    
  else    
    n := 4;    
  end if;    
    
  if v_lin_tag is null and v_col_tag is not null then    
      n := 3;    
  end if;    
    
  if v_lin_tag is not null and v_col_tag is null then    
      n := 2;    
  end if;    
    
  v_lin_tag := NVL(p_lin, 'Resumo');    
  v_col_tag := NVL(p_col, 'Resumo');    
    
v_pos := ' 2 ';    
  for r1 in c1 loop    
    
v_pos := ' 2.1 ';       
     for i in 1..n loop    
    
v_pos := ' 2.2 ';          
      v_col := replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
/*replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(  */  
--:P4204_COLUNA    
p_col    
,'F{ANO}',R1.Ano)    
,'F{DNAME}',R1.dname)    
,'F{LOC}',R1.loc)    
,'F{DEPTO}',r1.dname)    
,'F{ENAME}',R1.ENAME)    
,'F{GERENTE}',R1.GERENTE)    
,'F{JOB}',R1.JOB)    
,'F{LOC}',R1.LOC)    
,'F{TRIMESTRE}',R1.Trimestre)    
,'F{ENAME}',R1.ename)    
/*,'F{GRUPO}',R1.Grupo)    
,'F{LINHA}',R1.Linha)    
,'F{ORIGEM}',R1.Origem)    
,'F{POLO}',R1.Polo)    
,'F{PROD_PRINCIPAL}',R1.Prod_principal)    
,'F{PRODUTO}',R1.Produto)    
,'F{RESPONSAVEL}',R1.Responsavel)    
,'F{SEGMENTO}',R1.Segmento)    
,'F{TIPO_CLIENTE}',R1.Tipo_cliente)    
,'F{UF}',R1.Uf)    
,'F{UNIDADE}',R1.Unidade)*/;    
    
v_pos := ' 2.3 ';          
       v_lin := replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
/*replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(    
replace(  */  
--:P4204_LINHA2    
p_lin    
,'F{ANO}',R1.Ano)    
,'F{DNAME}',R1.dname)    
,'F{LOC}',R1.loc)    
,'F{DEPTO}',NVL(R1.dname,'Sem Depto'))    
,'F{ENAME}',R1.ENAME)    
,'F{GERENTE}',R1.GERENTE)    
,'F{JOB}',R1.JOB)    
,'F{SEMESTRE}',R1.Semestre)    
,'F{TRIMESTRE}',R1.Trimestre)    
,'F{ENAME}',R1.ename)    
/*,'F{GRUPO}',R1.Grupo)    
,'F{LINHA}',R1.Linha)    
,'F{ORIGEM}',R1.Origem)    
,'F{POLO}',R1.Polo)    
,'F{PROD_PRINCIPAL}',R1.Prod_principal)    
,'F{PRODUTO}',R1.Produto)    
,'F{RESPONSAVEL}',R1.Responsavel)    
,'F{SEGMENTO}',R1.Segmento)    
,'F{TIPO_CLIENTE}',R1.Tipo_cliente)    
,'F{UF}',R1.Uf)    
,'F{UNIDADE}',R1.Unidade)*/;    
    
    
/*    
      v_col := 'Resumo';    
      v_lin := 'Resumo';    
*/    
    
/*    
v_col := NVL(REPLACE(REPLACE(REPLACE(REPLACE(:P4204_COLUNA,'F{CARGO}',R1.CARGO),'F{DEPARTAMENTO}',R1.DEPARTAMENTO),'F{ID_GERENTE}',R1.ID_GERENTE),'F{LOCAL}',R1.LOCAL),'RESUMO');    
    
    
v_lin := NVL(REPLACE(REPLACE(REPLACE(REPLACE(:P4204_LINHA2,'F{CARGO}',R1.CARGO),'F{DEPARTAMENTO}',R1.DEPARTAMENTO),'F{ID_GERENTE}',R1.ID_GERENTE),'F{LOCAL}',R1.LOCAL),'RESUMO');    
*/    
 
v_pos := ' 2.4 ';       
      if i = 2 and v_col IS NOT NULL  AND v_lin IS NOT NULL then    
          v_lin := '___{TOTAL}L';    
      elsif i = 3 then    
          v_col := CASE WHEN v_col IS NOT NULL THEN '___{TOTAL}C' END;    
      elsif i = 4 and v_col IS NOT NULL AND v_lin IS NOT NULL  then    
          v_col := CASE WHEN v_col IS NOT NULL THEN '___{TOTAL}C' END;    
          v_lin := '___{TOTAL}L';    
      end if;    
    
v_pos := ' 2.5 ';          
      lin(':'||v_lin||':') := 1;    
      col(':'||v_col||':') := 1;    
    
    

    
-- SUM    
     if v_tipo_resumo IN ( 'SOMA_VENDA','SOMA_LUCRO','SOMA_QTDE') THEN    
      if  v_tipo_resumo  = 'SOMA_LUCRO' THEN    
           if NOT lxc.EXISTS(':'||v_lin||'::'||v_col||':') THEN    
                lxc(':'||v_lin||'::'||v_col||':') := NVL(r1.vl_realizado,0);    
           else    
                lxc(':'||v_lin||'::'||v_col||':') := lxc(':'||v_lin||'::'||v_col||':') + NVL(r1.vl_realizado,0);    
           end if;    
           v_nome := 'VALORES REALIZADOS';    

    end if;    
END IF;    
      -- FIM SUM    
    
    
    
    

    
v_pos := ' 2.6 ';          
      if  v_tipo_resumo = 'PCT_VENDA' THEN    
    
               if i = 1 then    
               if lxc2.EXISTS('TOTAL') THEN    
                        lxc2('TOTAL')  := lxc2('TOTAL') + NVL(r1.vl_realizado,0);    
               else    
                       lxc2('TOTAL') :=  NVL(r1.vl_realizado,0);    
                end if;    
               end if;    
    
    
      if NOT lxc1.EXISTS(':'||v_lin||'::'||v_col||':') THEN    
           lxc1(':'||v_lin||'::'||v_col||':')  := NVL(r1.vl_realizado,0);    
      else    
           lxc1(':'||v_lin||'::'||v_col||':')  := lxc1(':'||v_lin||'::'||v_col||':') + NVL(r1.vl_realizado,0);    
       end if;    
       lxc(':'||v_lin||'::'||v_col||':') := 1;    
       v_nome := '% sobre o Total das Vendas';    
       END IF;    
    
    
      n_taml := greatest(length(':'||v_lin||':'),n_taml);    
      n_tamc := greatest(length(':'||v_col||':'),n_tamc,15);    
      tamc(':'||v_col||':') := greatest(length(':'||v_col||':'),17);    
    end loop;    
  end loop;    
    
if /*:p4204_tipo_resumo*/ v_tipo_resumo = 'PCT_VENDA' THEN    
   v_ind := lxc.FIRST;    
   loop    
        exit when v_ind is null;    
        lxc(v_ind) := (lxc1(v_ind)/lxc2('TOTAL')) * 100;    
        v_ind := lxc.NEXT(v_ind);    
   end loop;    
end if;    
    
v_pos := ' 3 ';    
    
    
  -- Conta Quantidade de Linhas e Colunas    
  v_lin := lin.FIRST;    
  i := 0;    
  loop    
       exit when v_lin is null;    
       i := i + 1;    
        --    
        for ix in 1..pck_cnpivot.qtd(v_lin)-1 loop    
    
             -- Controle rowspan     
             if lin.count <> i  then    
                 for iqlx in 1..pck_cnpivot.qtd(v_lin) loop    
                     nqlx := v_lin;    
                     vqlx := pck_cnpivot.get_tag_agreg(v_lin,iqlx);    
                     qlx(vqlx)(nqlx).vl := nqlx;    
                     IF qly.exists(vqlx) THEN    
                         IF not qly(vqlx).exists(nqlx) then    
                              qly(vqlx)(nqlx).vl := 1;    
                          else    
                              qly(vqlx)(nqlx).vl := qly(vqlx)(nqlx).vl + 1;    
                         end if;    
                      else     
                          qly(vqlx)(nqlx).vl := 1;    
                      END IF;    
                 end loop;    
             end if;    
                 
             --    
     
        end loop;    
        --    
        v_lin := lin.NEXT(v_lin);    
  end loop;    
  -- [FIM] Conta Quantidade de Linhas e Colunas    
    
-- Numera as Colunas da Matriz Cabecalho    
  v_ind := col.FIRST;    
  i := 0;    
  loop    
       exit when v_ind IS NULL;    
       --    
       i := i + 1;    
       if v_linha IS NULL THEN    
          v_linha := '! 000000 !'||LPAD(' ',n_taml,' ')||' ';    
       end if;    
    
       n_tamc :=  tamc(v_ind);    
       v_linha := v_linha ||'!'|| LPAD(i,n_tamc,' ')||' ';    
       col(v_ind) := i;    
           
v_pos := ' 3.1 ';    
       -- Controle linspan colspan    
       if col.count <> i  then    
v_pos := ' 3.1.1 ';             
           for iqcx in 1..pck_cnpivot.qtd(v_col_tag) loop    
v_pos := ' 3.1.2 ';                          
               nqcx := pck_cnpivot.get_tag_agreg(v_ind,iqcx);    
v_pos := ' 3.1.3 ';                                         
               vqcx := pck_cnpivot.get_tag_agreg(v_col_tag,iqcx);    
v_pos := ' 3.1.4 ';                                                        
               qcx(vqcx)(nqcx).vl := nqcx;    
v_pos := ' 3.1.5 ';                                                        
               IF qcy.exists(vqcx) THEN    
                   IF not qcy(vqcx).exists(nqcx) then    
                        qcy(vqcx)(nqcx).vl := 1;    
                    else    
                        qcy(vqcx)(nqcx).vl := qcy(vqcx)(nqcx).vl + 1;    
                   end if;    
                else     
                    qcy(vqcx)(nqcx).vl := 1;    
                END IF;    
           end loop;    
       end if;    
           
       --    
       v_ind := col.NEXT(v_ind);    
  end loop;    
  -- Mostra Colunas do Cabecalho Numerado    
  v_linha := v_linha ||'!';    
  v_linha := NULL;    
 -- Fim numeracAO    
    
    
    
  -- ********************************************************************************    
  -- 1a Parte do cubo    
  -- A coluna Vazio, O nome da Coluna, os valores da coluna e a descrição do Total    
  -- ********************************************************************************    
  -- Monta Colunas da Matriz Cabecalho    
v_pos := ' 3.1.6 ';                                                          
 For ix in 1..pck_cnpivot.qtd(v_col_tag)-1 loop    
v_pos := ' 3.1.7 ';                                                          
      v_linha := NULL;    
      v_ind := col.FIRST;    
      i := 0;    
v_pos := ' 3.1.8 ';                                                                
      loop    
           exit when v_ind IS NULL;    
           --    
           i := i + 1;    
               
v_pos := ' 3.1.9 ';                                                                           
               
               
           n_col := n_col + 1;    
v_pos := ' 3.1.10 ';                                                                           
           if v_linha IS NULL THEN    
              -- A coluna Vazio, o nome da Coluna    
              v_linha := case when ix = 1 then    
                         '<td class="cab col lin neg" colspan="'||pck_cnpivot.qtd(v_lin_tag)||'" rowspan="'||TO_CHAR(pck_cnpivot.qtd(v_col_tag)-1) ||'">'||v_nome||'    </td>'    
                         end ||    
                         '<td class="cab col lin neg" rowspan="1" '||case when ix =pck_cnpivot.qtd(v_lin_tag) then ' colspan"2"' end  ||'>'||REPLACE(REPLACE(pck_cnpivot.get_tag(v_col_tag,ix),'F{'),'}');    
           end if;    
    
v_pos := ' 3.1.11 ';                                                                           
    
           n_tamc :=  tamc(v_ind);    
           -- Os valores da coluna e a descrição do total    
v_pos := ' 3.1.12 ';       
           -- Controle colspan                                                                                   
           if qcx.EXISTS(pck_cnpivot.get_tag_agreg(v_col_tag,ix)) AND col.count <>  i THEN    
v_pos := ' 3.1.12.1 ';                                                                                        
               vqcx := pck_cnpivot.get_tag_agreg(v_col_tag,ix);    
v_pos := ' 3.1.12.2 ';                                                                                                       
               if qci <= qcx(vqcx).count * pck_cnpivot.qtd(vqcx) then    
v_pos := ' 3.1.12.3 v_ind '||v_ind ||' ix ' || ix ||'=pck_cnpivot.get_tag_agreg(v_ind,ix)='||pck_cnpivot.get_tag_agreg(v_ind,ix)||'=vqcx='||vqcx;                     
                 if pck_cnpivot.get_tag_agreg(v_ind,ix) = qcx(vqcx)(pck_cnpivot.get_tag_agreg(v_ind,ix)).vl and    
                   not qcxt.EXISTS(qcx(vqcx)(pck_cnpivot.get_tag_agreg(v_ind,ix)).vl) then    
v_pos := ' 3.1.12.4 ';                       
                   v_linha := v_linha ||'</td><td class="cab col neg cen" colspan="'||TO_CHAR(qcy(vqcx)(pck_cnpivot.get_tag_agreg(v_ind,ix)).vl ) ||'" '||case when ix = pck_cnpivot.qtd(v_col_tag)-1 then ' rowspan="2"' end ||'> '||/* 'pck_cnpivot.get_tag(v_col_tag,ix)=' || pck_cnpivot.get_tag(v_col_tag,ix)|| ' ' || 'col.count=' ||col.count || ' i='||i ||' qci='||qci||' '||'qcx(vqcx).count'||qcx(vqcx).count||' '||*/pck_cnpivot.get_tag(v_ind,ix)||' ';    
v_pos := ' 3.1.12.5 ';                       
                   qci := qci + 1;    
v_pos := ' 3.1.12.6 ';                       
                   qcxt(qcx(vqcx)(pck_cnpivot.get_tag_agreg(v_ind,ix)).vl).vl := 1;    
v_pos := ' 3.1.12.7 ';    
                 end if;    
               end if;    
           else    
v_pos := ' 3.1.12.8 ';                 
               v_linha := v_linha ||'</td><td class="cab col neg cen'||case when col.count = i then ' neg tot' end   ||'  " '||case when col.count = i then ' colspan="2" ' end ||case when ix = pck_cnpivot.qtd(v_col_tag)-1 then ' rowspan="2"' end ||    
                           case when ix = pck_cnpivot.qtd(v_col_tag) then ' rowspan="2"' end ||'> '|| pck_cnpivot.get_tag(v_ind,ix) ||' ';    
           end if;                               
           col(v_ind) := i;    
v_pos := ' 4.1 ';    
           --    
           v_ind := col.NEXT(v_ind);    
      end loop;    
    
v_pos := ' 4.2 ';    
      -- Mostra Colunas do Cabecalho    
      v_linha := REPLACE(v_linha,'___{TOTAL}C', ' Totais ');    
v_pos := ' 4.2.1 ';    
      v_linha := v_linha ||'</td>';    
v_pos := ' 4.2.2 ';    
      htp.p('<tr>'||substr(v_linha,1,32000) ||'</td></tr>');    
    
v_pos := ' 4.3 ';    
End loop;    
    
  -- ================================================================================    
  -- FIM    
  -- 1a Parte do cubo    
  -- ================================================================================    
    
    
  -- ********************************************************************************    
  -- 2a Parte do cubo    
  -- O Nome das Linhas e a coluna vazio para alinhar com o nome das Colunas    
  -- ********************************************************************************    
    
v_pos := ' 4.4 ';    
  -- Monta Linhas da Matriz    
  v_ind := lin.FIRST;    
  loop    
       exit when v_ind IS NULL;    
       n_lin := n_lin + 1;    
       -- Cabecalho da Linhas    
       if n_lin = 1 then    
          -- O nome das Linhas    
          v_linha := '<tr>';    
          For ix in 1..pck_cnpivot.qtd(v_lin_tag) loop    
             v_linha := v_linha ||'<td class="cab lin neg"'  ||case when ix = pck_cnpivot.qtd(v_lin_tag)-1 then ' colspan="2" ' end ||'>'|| replace(replace(pck_cnpivot.get_tag(v_lin_tag,ix),'F{'),'}')||'</td>';    
          end loop;    
          -- A coluna Vazio para alinhar com o nome das Colunas    
--          v_linha := v_linha || '<td class="cab lin sep vaz"> #* </td></tr>';    
         v_linha := v_linha || ' </td></tr>';    
         htp.p(substr(v_linha,1,32000));    
       end if;    
       --    
v_pos := ' 4.5 ';    
  -- ================================================================================    
  -- FIM    
  -- 2a Parte do cubo    
  -- ================================================================================    
    
    
    
  -- ********************************************************************************    
  -- 3a Parte do cubo    
  -- Os Valores das Linhas e Colunas Cruzados    
  -- ********************************************************************************    
        -- Linhas X colunas    
        v_linha := '<tr>';    
        qli := 0;    
        For ix in 1..pck_cnpivot.qtd(v_lin_tag)-1 loop    
           -- Última coluna da linha    
           -- Valores das Linhas    
               
               -- Controle rowspan                                                                                   
               if n_lin < lin.count THEN    
    v_pos := ' l3.1.12.1 ';                                                                                        
                   vqlx := pck_cnpivot.get_tag_agreg(v_ind,ix);    
                   if NOT tel.EXISTS(vqlx) then    
    v_pos := ' l3.1.12.3  ';                     
                       v_linha := v_linha ||'<td class="cab lin neg' ||case when n_lin = lin.count then ' neg tot ' end  ||'" rowspan="'||qlx(pck_cnpivot.get_tag_agreg(v_ind,ix)).count||'" ' || case when ix = pck_cnpivot.qtd(v_lin_tag)-1 then ' colspan="3" ' end ||    
                              '>'|| pck_cnpivot.get_tag(v_ind,ix) ||'</td>';                           
    v_pos := ' l3.1.12.5 ';                       
                        
                       tel(vqlx) := 1;    
    v_pos := ' l3.1.12.7 ';    
                     end if;    
               else    
               
                   v_linha := v_linha ||'<td class="cab lin neg' ||case when n_lin = lin.count then ' neg tot ' end  ||'" ' || case when ix = pck_cnpivot.qtd(v_lin_tag)-1 then ' colspan="3" ' end ||    
                              '>'|| pck_cnpivot.get_tag(v_ind,ix) ||'</td>';    
               end if;    
                   
        end loop;    
    
       -- Matriz    
       -- Marca os Numeros das Colunas    
       v_indc := col.FIRST;    
v_pos := ' 4.6.-2 ';    
       i := 0;    
       loop    
           exit when v_indc IS NULL;    
           --    
v_pos := ' 4.6.-1 ';    
           n_tamc :=  tamc(v_indc);    
           i := i + 1;    
v_pos := ' 4.6.0 '||I || ' ' ||V_INDC || ' ' ||col.count || ' ' || LIN.COUNT || ' ' || N_LIN || 'COLC ' || col(v_indc);    
           v_linha :=  v_linha || '<td class="cel'||case when col.count = i or lin.count = n_lin then ' neg tot ' end ||'"> F{'||col(v_indc)|| '} </td>';    
           --    
    
v_pos := ' 4.6 ';    
    
           v_indc := col.NEXT(v_indc);    
       end loop;    
    
v_pos := ' 4.6.1 ';    
       -- Posiciona os valores nas colunas    
       v_indc := col.FIRST;    
       i := 0;    
       loop    
           exit when v_indc IS NULL;    
           --    
           if lxc.EXISTS(v_ind||v_indc) THEN    
               n_tamc :=  tamc(v_indc);    
v_pos := ' 4.6.2 ';    
               v_linha := REPLACE(v_linha,'F{'||col(v_indc)|| '}',    
                                          LPAD(TO_CHAR(lxc(v_ind||v_indc),V_FORMATO),n_tamc,' '));    
           END IF;    
           --    
           i := i + 1;    
           v_indc := col.NEXT(v_indc);    
       end loop;    
       --    
    
    
v_pos := ' 5 ';    
       -- Retira Pontos Marcados e n?o preenchidos    
       v_indc := col.FIRST;    
       i := 0;    
       loop    
           exit when v_indc IS NULL;    
           --    
           n_tamc :=  tamc(v_indc);    
           v_linha := REPLACE(v_linha,'F{'||col(v_indc)|| '}',    
                                      LPAD(' ',n_tamc,' '));    
           --    
           i := i + 1;    
           v_indc := col.NEXT(v_indc);    
       end loop;    
       --    
      if n_lin = lin.count then    
          v_linha := REPLACE(v_linha,'___{TOTAL}L',' Totais ');    
      end if;    
    
       v_linha := v_linha ||'</tr>';    
    
    
--      htp.p(substr(v_linha,1,32000));    
    
    
       -- Ordena    
       --    
       io := io + 1;    
       tabo(io).linha    := v_linha;    
       tabo(io).ind      := v_ind;    
    
       if /*:p4204_ordem*/ v_ordem is not null then    
    
                   if /*:P4204_ORDEM*/ v_ordem = 'TOTAL'  then    
                     v_colo := COL.LAST;    
                   else    
                     v_colo := ':' ||/*:P4204_ORDEM*/ v_ordem||':';    
                   end if;    
                   if v_ind <> lin.last then    
                       IF lxc.exists(v_ind||v_colo) then    
                             tabo(io).vl_ordem := TRUNC(lxc(v_ind||v_colo)*100);    
                       else    
                             tabo(io).vl_ordem := 0;    
                       end if;    
                   else    
                        tabo(io).vl_ordem := LPAD('9',32,'9');    
                        tabo(io).vl_ordem := tabo(io).vl_ordem * -1;    
                   end if;    
    
       else    
    
             htp.p(substr(v_linha,1,32000));    
    
       end if;    
       --    
       --    
       v_ind := lin.NEXT(v_ind);    
  end loop;    
    
   -- Mostra ordenado    
   if /*:p4204_ordem*/ v_ordem is not null then    
    
               for i in tabo.first..tabo.last loop    
                 tabod(LPAD(tabo(i).vl_ordem,32,'0')||tabo(i).ind).linha := tabo(i).linha;    
                 tabod(LPAD(tabo(i).vl_ordem,32,'0')||tabo(i).ind).ind   := tabo(i).ind;    
               end loop;    
    
    
                   v_ind := tabod.last;    
                   loop    
                     exit when v_ind IS NULL;    
                     htp.p(tabod(v_ind).linha);    
                     v_ind := tabod.prior(v_ind);    
                   end loop;    
    
      end if;    

  n_lin := n_lin - 1;
  n_col := n_col - 1; 
  htp.p('Total de ' ||n_lin ||' Linha(s) e ' || n_col || ' Coluna(s).');    
    
 -- htp.p('<td class="cab lin">FIM</td>');    
  htp.p('</td></tbody></table id="tabela" class="tab">');    
    
    
    
    
exception    
  when others then    
      raise_application_error(-20100,'pos '|| v_pos || sqlerrm);    
    
end prc_cubo_emp;
/