FROM ruby:3.2.2

ADD . /moving-sale
WORKDIR /moving-sale

RUN apt-get update
RUN apt-get -y install vim libvips

RUN bundle config set --local without 'development test'
RUN bundle install

ENV RAILS_ENV production
ENV RAILS_SERVE_STATIC_FILES true
ENV RAILS_LOG_TO_STDOUT true

RUN bundle exec rails assets:precompile

COPY ./bin/entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

CMD ["rails", "server", "-b", "0.0.0.0"]
