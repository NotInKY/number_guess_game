#!/bin/bash

#Script to play number guessing game and store results

PSQL="psql -X --username=freecodecamp --dbname=number_guess --no-align --tuples-only -c"

GET_NAME(){
  #Collect user's name
  echo -e "\nEnter your username:"
  read USERNAME

  #Find out if user is new or returning
  USER_LOOKUP=$($PSQL "SELECT COUNT(*) FROM users WHERE name = '$USERNAME'")

  #If returning user
  if [[ $USER_LOOKUP > 0 ]]
  then
    #Count user's previous games played and identify their lowest number of guesses
    GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games LEFT JOIN users USING(user_id) WHERE name = '$USERNAME'")
    BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games LEFT JOIN users USING(user_id) WHERE name = '$USERNAME'")
    echo -e "\nWelcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."

  #If new user
  else
    #Insert username into users table
    USER_INSERT=$($PSQL "INSERT INTO users(name) VALUES('$USERNAME')")
    echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."
  
  fi

PLAY_GAME

}

PLAY_GAME() {
  #Generate random number 1-1000
  NUMBER=$(( RANDOM % 1000 + 1 ))
  echo $NUMBER for testing

	#Inititalize counter and loop condition
	GUESS_COUNTER=0
  IS_CORRECT='False'

  echo -e "\nGuess the secret number between 1 and 1000:"

	while [[ $IS_CORRECT == 'False' ]]
  do
	  #Collect user's guess
	  read GUESS

		#If an integer
		if [[ $GUESS =~ ^-?[0-9]+$ ]]
		then

	    #If correct
      if (( $GUESS == $NUMBER ))
      then
			  #increment guesses counter 
  		  (( GUESS_COUNTER += 1 ))

        #ADD TO GAMES PSQL TABLE
        USER_ID=$($PSQL "SELECT user_id FROM users WHERE name = '$USERNAME' LIMIT 1")
        GAME_RESULTS=$($PSQL "INSERT INTO games(user_id, guesses) VALUES('$USER_ID', '$GUESS_COUNTER')")
        echo "You guessed it in $GUESS_COUNTER tries. The secret number was $NUMBER. Nice job!"

        #Stop gameplay loop
        IS_CORRECT='True'

		  #If guess higher than number
		  elif (( $GUESS > $NUMBER ))
		  then
  		  #increment guesses counter
  		  (( GUESS_COUNTER += 1 ))
  		  echo "It's lower than that, guess again:"

  	  #If guess lower than NUMBER
		  elif (( $GUESS < $NUMBER ))
		  then
			  #increment guesses counter 
  		  (( GUESS_COUNTER += 1 ))
			  echo "It's higher than that, guess again:"
      fi

  	#If not an integer
    else
      #increment guesses counter
  	  (( GUESS_COUNTER += 1 ))
		  #Request another guess
  	  echo That is not an integer, guess again:
  	fi
    
  done

}


GET_NAME
