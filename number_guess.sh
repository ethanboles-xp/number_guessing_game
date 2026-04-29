#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate secret number
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Ask for username
echo "Enter your username:"
read USERNAME


USER_DATA=$($PSQL "SELECT user_id, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  # New user 
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Insert the new user into the database
  INSERT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  # Fetch the new user's ID
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
  GAMES_PLAYED=0
  BEST_GAME=""
else
  # Returning user 
  USER_ID=$(echo $USER_DATA | cut -d'|' -f1)
  GAMES_PLAYED=$(echo $USER_DATA | cut -d'|' -f2)
  BEST_GAME=$(echo $USER_DATA | cut -d'|' -f3)
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Guessing loop 
echo "Guess the secret number between 1 and 1000:"
NUMBER_OF_GUESSES=0

while true
do
  read GUESS

  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    (( NUMBER_OF_GUESSES++ ))
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    (( NUMBER_OF_GUESSES++ ))
    echo "It's lower than that, guess again:"
  else
    # Correct guess!
    (( NUMBER_OF_GUESSES++ ))
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

# Update database
    NEW_GAMES=$(( GAMES_PLAYED + 1 ))
    UPDATE_GAMES=$($PSQL "UPDATE users SET games_played=$NEW_GAMES WHERE user_id=$USER_ID")

    if [[ -z $BEST_GAME || $NUMBER_OF_GUESSES -lt $BEST_GAME ]]
    then
      UPDATE_BEST=$($PSQL "UPDATE users SET best_game=$NUMBER_OF_GUESSES WHERE user_id=$USER_ID")
    fi

    break
  fi
done