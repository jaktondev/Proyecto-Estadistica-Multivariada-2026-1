# Creacion del dataset correcto para el proyecto de Estadistica
import pandas as pd

datasets = ["./issues.csv", "./prs.csv", "./repos.csv", "./languages.csv"]
"""
issues(3373 filas):
name,year,quarter,count
Ruby,2011,3,965
JavaScript,2011,3,694

prs(3463 filas):
name,year,quarter,count
Ruby,2011,3,632
PHP,2011,3,484

repos(454 filas):
language,num_repos
JavaScript,1100421
CSS,813443

languages(4304 filas):
pldb_id,title,description,type,appeared,creators,website,domain_name,domain_name_registered,reference,isbndb,book_count,semantic_scholar,language_rank,github_repo,github_repo_stars,github_repo_forks,github_repo_updated,github_repo_subscribers,github_repo_created,github_repo_description,github_repo_issues,github_repo_first_commit,github_language,github_language_tm_scope,github_language_type,github_language_ace_mode,github_language_file_extensions,github_language_repos,wikipedia,wikipedia_daily_page_views,wikipedia_backlinks_count,wikipedia_summary,wikipedia_page_id,wikipedia_appeared,wikipedia_created,wikipedia_revision_count,wikipedia_related,features_has_comments,features_has_semantic_indentation,features_has_line_comments,line_comment_token,last_activity,number_of_users,number_of_jobs,origin_community,central_package_repository_count,file_type,is_open_source
java,Java,NA,pl,1995,James Gosling,https://oracle.com/java/,NA,NA,NA,400,401,37,0,NA,NA,NA,NA,NA,NA,NA,NA,NA,Java,source.java,programming,java,java jav,11529980,https://en.wikipedia.org/wiki/Java_(programming_language),5242,11543,"Java is a general-purpose computer programming language that is concurrent, class-based, object-oriented, and specifically designed to have as few implementation dependencies as possible. It is intended to let application developers ""write once, run anywhere"" (WORA), meaning that compiled Java code can run on all platforms that support Java without the need for recompilation. Java applications are typically compiled to bytecode that can run on any Java virtual machine (JVM) regardless of computer architecture. As of 2016, Java is one of the most popular programming languages in use, particularly for client-server web applications, with a reported 9 million developers. Java was originally developed by James Gosling at Sun Microsystems (which has since been acquired by Oracle Corporation) and released in 1995 as a core component of Sun Microsystems' Java platform. The language derives much of its syntax from C and C++, but it has fewer low-level facilities than either of them. The original and reference implementation Java compilers, virtual machines, and class libraries were originally released by Sun under proprietary licenses. As of May 2007, in compliance with the specifications of the Java Community Process, Sun relicensed most of its Java technologies under the GNU General Public License. Others have also developed alternative implementations of these Sun technologies, such as the GNU Compiler for Java (bytecode compiler), GNU Classpath (standard libraries), and IcedTea-Web (browser plugin for applets). The latest version is Java 9, released on September 21, 2017, and is one of the two versions currently supported for free by Oracle. Versions earlier than Java 8 are supported by companies on a commercial basis; e.g. by Oracle back to Java 6 as of October 2017 (while they still ""highly recommend that you uninstall"" pre-Java 8 from at least Windows computers).",15881,1995,2001,7818,javascript pizza ada csharp eiffel mesa modula-3 oberon objective-c ucsd-pascal object-pascal beanshell chapel clojure ecmascript fantom gambas groovy hack jsharp kotlin php python scala seed7 vala java-bytecode jvm c oak linux solaris arm eclipse-editor html http mime java-server-pages motif-software android xml java-ee-version-history,TRUE,FALSE,TRUE,//,2022,5550123,85206,Sun Microsystems,NA,text,NA


"""
# Objetivo: Unir los datasets utilizando pandas para crear un dataset final que contenga la informacion relevante para el analisis estadistico.

# 1.- Unir issues y prs por name, year y quarter
issues_df = pd.read_csv(datasets[0])
prs_df = pd.read_csv(datasets[1])
issues_prs_df = pd.merge(issues_df, prs_df, on=["name", "year", "quarter"], suffixes=('_issues', '_prs'))

# 2.- Sumar las columnas para que solo quede una fila por name, es decir por cada lenguaje
issues_prs_df = issues_prs_df.groupby("name").agg({
    "count_issues": "sum",
    "count_prs": "sum"
}).reset_index()

# 3.- Unir el resultado anterior con repos por name = language
repos_df = pd.read_csv(datasets[2])
second_df = pd.merge(issues_prs_df, repos_df, left_on="name", right_on="language")
second_df.drop(columns=["language"], inplace=True)

# 4.- Unir el resultado anterior con languages por name = title (considerando mayusculas y minusculas)
languages_df = pd.read_csv(datasets[3])
# Solo usaremos las columnas type, number_of_users, number_of_jobs, is_open_source, line_comment_token, book_count
languages_df_reduced = languages_df[["title", "type", "number_of_users", "number_of_jobs", "is_open_source", "line_comment_token", "book_count"]]
# Para unir, ponemos todos los titulos en minusculas
second_df['name_lower'] = second_df['name'].str.lower()
languages_df_reduced['title_lower'] = languages_df_reduced['title'].str.lower()
final_df = pd.merge(second_df, languages_df_reduced, left_on="name_lower", right_on="title_lower")
final_df.drop(columns=["title", "name_lower", "title_lower"], inplace=True)


# Cambiar nulos en is_open_source por True
final_df['is_open_source'].fillna(True, inplace=True)

# Cambiar nulos en line_comment_token por "NA"
final_df['line_comment_token'].fillna("NA", inplace=True)


# Guardar el dataset final en un archivo CSV
final_df.to_csv("./final_dataset.csv", index=False)