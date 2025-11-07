from flask import Flask
import psycopg2
import os
from dotenv import load_dotenv

load_dotenv()  # Загружаем переменные из .env

app = Flask(__name__)

def get_db_connection():
    conn = psycopg2.connect(
        host=os.getenv('POSTGRES_HOST'),
        database=os.getenv('POSTGRES_DB'),
        user=os.getenv('POSTGRES_USER'),
        password=os.getenv('POSTGRES_PASSWORD'),
        port=os.getenv('POSTGRES_PORT')
    )
    return conn

@app.route('/')
def index():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute('SELECT name FROM users;')
        users = cur.fetchall()
        cur.close()
        conn.close()

        user_list = [user[0] for user in users]
        
        html_response = f"""
        <html>
        <body>
            <h1>Hello from Flask + PostgreSQL!</h1>
            <h2>Current users in DB:</h2>
            <ul>
                {''.join([f'<li>{user}</li>' for user in user_list])}
            </ul>
        </body>
        </html>
        """
        return html_response
        
    except Exception as e:
        return f"Error: {str(e)}"

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)