#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

#gerar o numero secreto
SECRET_NUMBER=$((1 + $RANDOM % 100))

echo "Enter your username:"
read USERNAME

#busca o usuario
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then 
  #cria novo usuario
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  #inseri no banco
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  #usuario já existe
  echo $USER_DATA | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses." 
  done
fi

echo "Guess the secret number between 1 and 1000:"
GUESS_COUNT=0
GUESS=-1 # inicializa com um valor que nunca será o SECRET_NUMBER

until [[ $GUESS -eq $SECRET_NUMBER ]]
do
  read GUESS
  ((GUESS_COUNT++)) # incrementa o número de tentativas

  #verificar se é um número inteiro
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  
  #se for menor
  elif [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  
  #se for maior
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  fi
done

echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"

#atualizando os valores do usuario no banco
UPDATE_GAMES=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME'")
UPDATE_BEST_GAME=$($PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE username = '$USERNAME' AND (best_game IS NULL OR $GUESS_COUNT < best_game)")
