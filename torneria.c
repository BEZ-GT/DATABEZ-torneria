#include <stdio.h> 
#include <stdlib.h>
#include "dependencies/include/libpq-fe.h"

# define PG_HOST "localhost" // oppure " localhost " o " postgresql "
# define PG_USER "postgres" // il vostro nome utente
# define PG_DB "TORNERIA" // il nome del database
# define PG_PASS "bomboclat" // la vostra password
# define PG_PORT 5432

void checkResults(PGresult* res, const PGconn* conn) {
    
    if (PQresultStatus(res) != PGRES_TUPLES_OK) {
        printf(" Risultati inconsistenti: %s\n", PQerrorMessage(conn));
        PQclear(res);
        exit(1) ;
    }
}

void exec_query(PGconn* conn, const char* query){

    PGresult* res = PQexec(conn,query);
    checkResults(res,conn);

    int tuple = PQntuples(res);
    int campi = PQnfields(res);
 
    for (int i=0; i<campi; i++) {
        printf("||%s||\t\t\t", PQfname(res, i));
    }
    
    printf("\n");

    for (int i=0; i<campi; i++) {
        printf("-----------------------------");
    }    
    
    printf("\n");

    for (int i=0; i<tuple; i++) {

        for (int j=0; j<campi; j++) {

            printf("%s\t\t\t", PQgetvalue(res, i, j));

        }

    printf("\n");
    }
    printf("\n\n\n");
    PQclear(res);    
}

int main(int argc, char** argv) {

char conninfo [250];
sprintf(conninfo, "user =%s password =%s dbname =%s host =%s port =%d", PG_USER, PG_PASS, PG_DB, PG_HOST, PG_PORT);    
PGconn* conn ;
conn = PQconnectdb(conninfo);

if (PQstatus(conn) != CONNECTION_OK) {
    printf("Errore di connessione : %s\n", PQerrorMessage(conn));
    PQfinish(conn);
    exit(1);
}
else printf("-------------------- Connessione avvenuta correttamente --------------------\n\n\n");

int selector = 6;

while(selector !=0 && PQstatus(conn) == CONNECTION_OK) {

    printf("------------------------ VISUALIZZAZIONE QUERY TORNERIA ------------------------\n\n"
           "|1| Nome, Cognome, Eta e Stipendio di Operatori di Torni con CN di tipo FANUC\n"
           "    in ordine decrescente di Stipendio.\n\n" 
           "|2| Produttore e Modello dei Torni costati almeno XXXXXX\n"
           "    gestiti da un Operatore con Eta compresa tra i 20 ed i 50 anni.\n\n"
           "|3| Codice, Giacenza Totale e Costo Totale dei Prodotti\n"
           "    aventi almeno 3500 unità totali immaggazzinate\n"
           "    in ordine decrescente di Costo Totale.\n\n"
           "|4| Giacenza Totale per ogni Categoria di Materiale\n"
           "    in ordine decrescente di Giacenza Totale.\n\n"
           "|5| ID, Produttore, Modello, Quantita Media di Produzione\n"
           "    e Costo del Tornio ripartito su tale Media per ogni Tornio\n"
           "    in ordine decrescente di Costo ripartito\n\n"
           "|0| USCITA...\n\n"
        
           "-> INDICARE LA QUERY DESIDERATA OPPURE TERMINARE IL PROGRAMMA\n\n"

        );
    
    scanf("%d",&selector);

    switch(selector) {

        case 1:
            printf("##################### Esecuzione Query 1 #####################\n\n");
            char* query1 = "SELECT nome, cognome, eta, stipendio "
                          "FROM operatore o,tornio t "
                          "WHERE o.tornio=t.id AND t.cn='FANUC' "
                          "ORDER BY stipendio DESC";
            exec_query(conn,query1);

            printf("Premere Invio per continuare...\n\n");
            while(getchar() != '\n') {} 
            while(getchar() != '\n') {} 
            break;
            
        case 2:
            printf("##################### Esecuzione Query 2 #####################\n\n"
                   "Inserire un valore limite inferiore per il costo del tornio\n\n");
            int costo = 0;
            scanf("%d",&costo);       
            char query2[250];
            sprintf(query2,"SELECT produttore,modello "
                          "FROM tornio t,operatore o "
                          "WHERE t.id=o.tornio AND t.costo>=%d AND o.eta<=50 AND o.eta>=20",costo);
            exec_query(conn,query2);
        
            printf("Premere Invio per continuare...\n\n");
            while(getchar() != '\n') {} 
            while(getchar() != '\n') {} 
            break;
        
        case 3:
            printf("##################### Esecuzione Query 3 #####################\n\n");
            char* query3 = "SELECT codice,giacenza,(costo*giacenza) as costo_totale "
                          "FROM prodotto p JOIN( "
                          "     SELECT prodotto,SUM(quantita) AS giacenza "
                          "     FROM giacenza_prodotto "
                          "     GROUP BY prodotto "
                          "     HAVING SUM(quantita)>=3500) AS g ON p.codice=g.prodotto "
                          "ORDER BY costo_totale DESC ";
            exec_query(conn,query3);
            
            printf("Premere Invio per continuare...\n\n");
            while(getchar() != '\n') {} 
            while(getchar() != '\n') {} 
            break;
        
        case 4:
            printf("##################### Esecuzione Query 4 #####################\n\n");
            char* query4 = "SELECT categoria,SUM(giacenza) AS giacenza "
                          "FROM materiale m JOIN ( "
                          "	    SELECT materiale,SUM(peso) AS giacenza "
                          "     FROM giacenza_materiale "
                          "     GROUP BY materiale) AS g ON m.unicode=g.materiale "
                          "GROUP BY categoria "
                          "ORDER BY giacenza DESC ";
            exec_query(conn,query4);
            
            printf("Premere Invio per continuare...\n\n");
            while(getchar() != '\n') {} 
            while(getchar() != '\n') {} 
            break;

        case 5:
            printf("##################### Esecuzione Query 5 #####################\n\n");
            char* query5 = "SELECT id,produttore,modello,media,ROUND((costo/media),2) AS costo_per_prodotto "
                          "FROM tornio t JOIN ( "
                          "SELECT tornio,ROUND(AVG(quantita)) AS media "
                          "FROM produzione WHERE fine IS NOT NULL "
                          "GROUP BY tornio) AS q ON t.id=q.tornio "
                          "ORDER BY costo_per_prodotto DESC ";
            exec_query(conn,query5);                             
            
            printf("Premere Invio per continuare...\n\n");
            while(getchar() != '\n') {} 
            while(getchar() != '\n') {} 
            break;
        
        case 0:
            printf("HASTA LA VISTA\n");
            selector=0;
            break;

    }

}

PQfinish(conn);
return 0;

}
