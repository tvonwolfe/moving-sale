FROM ruby:3.2.2

ADD . /moving-sale
WORKDIR /moving-sale

RUN apt-get update 
RUN apt-get -y install vim vips

RUN bundle config set --local without 'development test'
RUN bundle install
RUN bundle exec rails assets:precompile

ENV RAILS_ENV production
ENV RAILS_SERVE_STATIC_FILES true
ENV RAILS_LOG_TO_STDOUT true

COPY ./bin/entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

CMD ["rails", "server", "-b", "0.0.0.0"]
